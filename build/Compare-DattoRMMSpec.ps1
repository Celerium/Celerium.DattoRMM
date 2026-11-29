<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Compare-DattoRMMSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Compares the local DattoRMM OpenAPI spec with the online version

.DESCRIPTION
    The Compare-DattoRMMSpec.ps1 script downloads the public OpenAPI spec of the Datto RMM REST API
    (https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM) and compares it with the local
    copy that is used to generate the public functions (docs\DattoRMM-<version>.json)

    The spec is public, no API keys are needed to download it

    The script reports the endpoints (method & path) that were added, removed, or changed and the
    schemas (components) that were added, removed, or changed. An endpoint is changed when any part
    of its definition is different, such as its parameters, request body, responses, or summary

    Nothing is changed unless -UpdateLocal is used. With -UpdateLocal the local spec is replaced by the
    online spec & the old local spec is first copied to build\Archive\<date> so nothing is lost. After an
    update run New-PublicFunctions.ps1 to regenerate the functions. When the online spec has a new
    version number use Get-DattoRMMSpec.ps1 instead, so that the file name matches the version

    The script works on Windows PowerShell 5.1, PowerShell 7+, Linux, & macOS

    The Datto RMM spec has properties whose names only differ by case (OID & oid). ConvertFrom-Json
    can not read such objects, so the spec is read with ConvertFrom-Json -AsHashtable on PowerShell 7+
    & with the JavaScriptSerializer class on Windows PowerShell 5.1

    The specs are compared by their content (endpoints & schemas), so a spec that only differs in
    formatting, property order, or the build number of its version is reported as identical

.PARAMETER LocalPath
    Path to the local OpenAPI spec

    Default value: the newest (highest version) DattoRMM-<version>.json file in the docs folder

.PARAMETER Uri
    Url of the online OpenAPI spec

    Default value: https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM

.PARAMETER ReferencePath
    Compares the local spec with another spec file instead of an online spec

.PARAMETER UpdateLocal
    Replaces the local spec with the online spec when they are different

    The previous local spec is copied to build\Archive\<date> first

.PARAMETER FailOnDifference
    Throws an error when the specs are different so that a CI workflow or scheduled task fails

.EXAMPLE
    .\Compare-DattoRMMSpec.ps1

    Compares the local spec with the online spec & returns the differences

.EXAMPLE
    .\Compare-DattoRMMSpec.ps1 -ReferencePath .\Datto-RMM.json -Verbose

    Compares the local spec with a local copy of the spec & shows the progress

.EXAMPLE
    .\Compare-DattoRMMSpec.ps1 -UpdateLocal

    Replaces the local spec with the online spec when they are different

.EXAMPLE
    .\Compare-DattoRMMSpec.ps1 -FailOnDifference

    Throws an error (non zero exit code) when the specs are different

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region     [ Parameters ]

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$LocalPath,

        [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
        [ValidateNotNullOrEmpty()]
        [string]$Uri = 'https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM',

        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        [ValidateNotNullOrEmpty()]
        [string]$ReferencePath,

        [Parameter(Mandatory = $false)]
        [switch]$UpdateLocal,

        [Parameter(Mandatory = $false)]
        [switch]$FailOnDifference
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath = Split-Path -Path $PSScriptRoot -Parent

if (-not $LocalPath) {

    # The newest (highest version) DattoRMM-<version>.json file in the docs folder is used
    $SpecFiles = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'docs') -Filter 'DattoRMM-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^DattoRMM-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($SpecFiles.Count) { $LocalPath = ($SpecFiles | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName }
    else { $LocalPath = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'DattoRMM-2.0.0.json' }

}

if (-not (Test-Path -Path $LocalPath -PathType Leaf)) { throw "The local spec was not found at [ $LocalPath ]" }

$HttpMethods = 'get', 'post', 'put', 'patch', 'delete', 'head', 'options'

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function Test-SpecKey {
    # Case sensitive key lookup that works for Hashtable, OrderedHashtable, & Dictionary objects
    param ($Dictionary, [string]$Key)

    if ($Dictionary -isnot [System.Collections.IDictionary]) { return $false }
    return (@($Dictionary.Keys) -ccontains $Key)
}

function ConvertFrom-SpecJson {
    # Reads a JSON spec into dictionaries & arrays, objects can have property names that only differ by case
    param ([string]$Text, [string]$Source)

    try {
        if ($PSVersionTable.PSVersion.Major -ge 7) {
            return (ConvertFrom-Json -InputObject $Text -AsHashtable -Depth 200 -ErrorAction Stop)
        }

        Add-Type -AssemblyName System.Web.Extensions
        $Serializer = New-Object -TypeName System.Web.Script.Serialization.JavaScriptSerializer
        $Serializer.MaxJsonLength   = [int]::MaxValue
        $Serializer.RecursionLimit  = 1000
        return ,$Serializer.DeserializeObject($Text)
    }
    catch { throw "The spec from [ $Source ] is not valid JSON - $($_.Exception.Message)" }
}

function ConvertTo-CanonicalJson {
    # Creates a JSON string where the properties of every object are sorted so that the order of the properties does not matter
    param ($Value)

    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string]) { return (ConvertTo-Json -InputObject $Value -Compress) }
    if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
    if ($Value -is [datetime]) { return (ConvertTo-Json -InputObject $Value.ToString('o', [System.Globalization.CultureInfo]::InvariantCulture) -Compress) }
    if ($Value -is [System.ValueType]) { return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0}', $Value) }

    if ($Value -is [System.Collections.IDictionary]) {

        $Names = [string[]]@($Value.Keys)
        [System.Array]::Sort($Names, [System.StringComparer]::Ordinal)

        $Pairs = foreach ($Name in $Names) { (ConvertTo-Json -InputObject $Name -Compress) + ':' + (ConvertTo-CanonicalJson -Value $Value[$Name]) }
        return '{' + ($Pairs -join ',') + '}'

    }

    if ($Value -is [System.Collections.IEnumerable]) {
        $Items = foreach ($Item in $Value) { ConvertTo-CanonicalJson -Value $Item }
        return '[' + (@($Items) -join ',') + ']'
    }

    return (ConvertTo-Json -InputObject ([string]$Value) -Compress)
}

function Get-StringHash {
    param ([string]$Text)

    $Sha = [System.Security.Cryptography.SHA256]::Create()
    try { return [System.BitConverter]::ToString($Sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Text))) -replace '-', '' }
    finally { $Sha.Dispose() }
}

function Get-SpecIndex {
    # Creates a lookup of every endpoint & schema with the hash of its definition
    param ($Spec)

    $Endpoints = @{}
    $Schemas   = @{}

    $Paths = if ($Spec -is [System.Collections.IDictionary] -and (Test-SpecKey -Dictionary $Spec -Key 'paths')) { $Spec['paths'] } else { @{} }

    foreach ($Path in @($Paths.Keys)) {
        foreach ($Method in $HttpMethods) {

            $PathItem = $Paths[$Path]
            if ($PathItem -isnot [System.Collections.IDictionary] -or -not (Test-SpecKey -Dictionary $PathItem -Key $Method)) { continue }

            $Operation = $PathItem[$Method]
            $Key = "$($Method.ToUpper()) $Path"
            $Endpoints[$Key] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Operation)); Operation = $Operation }

        }
    }

    # A spec without components only has endpoints to compare
    $Components = if ($Spec -is [System.Collections.IDictionary] -and (Test-SpecKey -Dictionary $Spec -Key 'components') -and $Spec['components'] -is [System.Collections.IDictionary]) { $Spec['components'] } else { @{} }

    foreach ($Section in 'schemas', 'requestBodies', 'securitySchemes', 'parameters', 'responses') {

        if (-not (Test-SpecKey -Dictionary $Components -Key $Section)) { continue }
        $Items = $Components[$Section]
        if ($Items -isnot [System.Collections.IDictionary]) { continue }

        foreach ($Name in @($Items.Keys)) {
            $Schemas["$Section/$Name"] = [PSCustomObject]@{ Hash = (Get-StringHash -Text (ConvertTo-CanonicalJson -Value $Items[$Name])) }
        }

    }

    return [PSCustomObject]@{ Endpoints = $Endpoints; Schemas = $Schemas }
}

function Get-ChangedProperty {
    # Lists which parts of an endpoint (parameters, requestBody, responses, etc.) are different
    param ($Local, $Online)

    $Names = @(@($Local.Keys) + @($Online.Keys) | Select-Object -Unique)

    foreach ($Name in $Names) {
        $LocalJson  = if ((Test-SpecKey -Dictionary $Local -Key $Name)) { ConvertTo-CanonicalJson -Value $Local[$Name] } else { $null }
        $OnlineJson = if ((Test-SpecKey -Dictionary $Online -Key $Name)) { ConvertTo-CanonicalJson -Value $Online[$Name] } else { $null }
        if ($LocalJson -ne $OnlineJson) { $Name }
    }
}

function Compare-Index {
    param ($Local, $Online)

    $Added   = @($Online.Keys | Where-Object { -not $Local.ContainsKey($_) } | Sort-Object)
    $Removed = @($Local.Keys | Where-Object { -not $Online.ContainsKey($_) } | Sort-Object)
    $Changed = @($Local.Keys | Where-Object { $Online.ContainsKey($_) -and $Online[$_].Hash -ne $Local[$_].Hash } | Sort-Object)

    return [PSCustomObject]@{ Added = $Added; Removed = $Removed; Changed = $Changed }
}

function Get-SpecVersion {
    param ($Spec)

    if ($Spec -is [System.Collections.IDictionary] -and (Test-SpecKey -Dictionary $Spec -Key 'info') -and $Spec['info'] -is [System.Collections.IDictionary] -and (Test-SpecKey -Dictionary $Spec['info'] -Key 'version')) {
        return "$($Spec['info']['version'])"
    }
    return ''
}

#EndRegion  [ Helper Functions ]

#Region     [ Get Specs ]

Write-Verbose " - (1/4) - $(Get-Date -Format MM-dd-HH:mm) - Reading the local spec [ $LocalPath ]"

$LocalBytes = [System.IO.File]::ReadAllBytes($LocalPath)

Write-Verbose " - (2/4) - $(Get-Date -Format MM-dd-HH:mm) - Reading the reference spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {

    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }

    $Source      = $ReferencePath
    $OnlineBytes = [System.IO.File]::ReadAllBytes($ReferencePath)

}
else {

    $Source = $Uri

    # Windows PowerShell does not always negotiate TLS 1.2 by default
    if ($PSEdition -eq 'Desktop') {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }

    $Request = @{ Uri = $Uri; Method = 'GET'; UseBasicParsing = $true; ErrorAction = 'Stop' }

    try { $Response = Invoke-WebRequest @Request }
    catch { throw "Unable to download the online spec from [ $Uri ] - $($_.Exception.Message)" }

    $OnlineBytes = $Response.RawContentStream.ToArray()

}

$OnlineText = [System.Text.Encoding]::UTF8.GetString($OnlineBytes).TrimStart([char]0xFEFF)
if ($OnlineText.TrimStart() -notmatch '^\{') { throw "The spec from [ $Source ] is not a JSON document" }

# The online spec is stored without a byte order mark, the same way Get-DattoRMMSpec.ps1 saves it
$OnlineBytes = [System.Text.UTF8Encoding]::new($false).GetBytes($OnlineText)

#EndRegion  [ Get Specs ]

#Region     [ Compare ]

$Sha        = [System.Security.Cryptography.SHA256]::Create()
$LocalHash  = [System.BitConverter]::ToString($Sha.ComputeHash($LocalBytes)) -replace '-', ''
$OnlineHash = [System.BitConverter]::ToString($Sha.ComputeHash($OnlineBytes)) -replace '-', ''
$Sha.Dispose()

$Result = [PSCustomObject]@{
    Identical           = ($LocalHash -eq $OnlineHash)
    LocalPath           = $LocalPath
    Source              = $Source
    LocalVersion        = $null
    OnlineVersion       = $null
    AddedEndpoints      = @()
    RemovedEndpoints    = @()
    ChangedEndpoints    = @()
    AddedSchemas        = @()
    RemovedSchemas      = @()
    ChangedSchemas      = @()
    Updated             = $false
    ArchivePath         = $null
}

# Identical files do not need to be parsed, a spec that only differs in formatting is also reported as identical after parsing
if ($Result.Identical) {
    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - The files are identical, nothing to compare"
}
else {

    Write-Verbose " - (3/4) - $(Get-Date -Format MM-dd-HH:mm) - Comparing the endpoints & schemas"

    $LocalSpec  = ConvertFrom-SpecJson -Text ([System.Text.Encoding]::UTF8.GetString($LocalBytes).TrimStart([char]0xFEFF)) -Source $LocalPath
    $OnlineSpec = ConvertFrom-SpecJson -Text $OnlineText -Source $Source

    $Result.LocalVersion    = Get-SpecVersion -Spec $LocalSpec
    $Result.OnlineVersion   = Get-SpecVersion -Spec $OnlineSpec

    $LocalIndex     = Get-SpecIndex -Spec $LocalSpec
    $OnlineIndex    = Get-SpecIndex -Spec $OnlineSpec

    $Endpoints  = Compare-Index -Local $LocalIndex.Endpoints -Online $OnlineIndex.Endpoints
    $Schemas    = Compare-Index -Local $LocalIndex.Schemas -Online $OnlineIndex.Schemas

    $Result.AddedEndpoints      = $Endpoints.Added
    $Result.RemovedEndpoints    = $Endpoints.Removed
    $Result.ChangedEndpoints    = @(foreach ($Key in $Endpoints.Changed) {
        [PSCustomObject]@{
            Endpoint    = $Key
            Changes     = @(Get-ChangedProperty -Local $LocalIndex.Endpoints[$Key].Operation -Online $OnlineIndex.Endpoints[$Key].Operation)
        }
    })
    $Result.AddedSchemas        = $Schemas.Added
    $Result.RemovedSchemas      = $Schemas.Removed
    $Result.ChangedSchemas      = $Schemas.Changed

    # The bytes are different but every endpoint & schema is the same, such as a different order, formatting, or build number
    $Result.Identical = (-not $Endpoints.Added.Count) -and (-not $Endpoints.Removed.Count) -and (-not $Endpoints.Changed.Count) -and
                        (-not $Schemas.Added.Count) -and (-not $Schemas.Removed.Count) -and (-not $Schemas.Changed.Count)

}

#EndRegion  [ Compare ]

#Region     [ Update Local ]

Write-Verbose " - (4/4) - $(Get-Date -Format MM-dd-HH:mm) - Updating the local spec"

if ($UpdateLocal -and -not $Result.Identical) {

    $LocalNumber    = if ($Result.LocalVersion -match '^v?(\d+(\.\d+)*)') { $Matches[1] } else { $Result.LocalVersion }
    $OnlineNumber   = if ($Result.OnlineVersion -match '^v?(\d+(\.\d+)*)') { $Matches[1] } else { $Result.OnlineVersion }
    if ($LocalNumber -ne $OnlineNumber) {
        Write-Warning "The online spec has a different version [ $OnlineNumber ] than the local spec [ $LocalNumber ], use Get-DattoRMMSpec.ps1 to save it with a matching file name"
    }

    $ArchiveFolder  = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')
    $ArchiveFile    = Join-Path -Path $ArchiveFolder -ChildPath (Split-Path -Path $LocalPath -Leaf)

    if ($PSCmdlet.ShouldProcess($LocalPath, "Replace with the online spec (the old spec is copied to [ $ArchiveFile ])")) {

        New-Item -Path $ArchiveFolder -ItemType Directory -Force > $null
        Copy-Item -Path $LocalPath -Destination $ArchiveFile -Force
        [System.IO.File]::WriteAllBytes($LocalPath, $OnlineBytes)

        $Result.Updated     = $true
        $Result.ArchivePath = $ArchiveFile

        Write-Verbose "The local spec was replaced. Run New-PublicFunctions.ps1 to regenerate the functions"

    }

}

#EndRegion  [ Update Local ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

$Result

if ($FailOnDifference -and -not $Result.Identical) {
    throw "The local spec [ $LocalPath ] is different from [ $Source ]: $($Result.AddedEndpoints.Count) endpoints added, $($Result.RemovedEndpoints.Count) removed, $($Result.ChangedEndpoints.Count) changed"
}
