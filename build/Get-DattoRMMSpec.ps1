<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-DattoRMMSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Downloads the latest online Datto RMM OpenAPI spec to the docs folder

.DESCRIPTION
    The Get-DattoRMMSpec.ps1 script downloads the public OpenAPI spec of the Datto RMM REST API
    (https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM) and saves it to the docs folder
    with the following naming convention:

        {product}-{version}.json

    The product is DattoRMM & the version is the leading version number of the info.version value of
    the spec. Datto adds a build number to the version (2.0.0 (Build 327_...)) which is not part of the
    file name, such as DattoRMM-2.0.0.json

    The spec is public, no API keys are needed to download it. The spec is saved exactly as it is
    downloaded so that it always matches the vendor's spec

    The Datto RMM spec has properties whose names only differ by case (OID & oid), so it is read with
    ConvertFrom-Json -AsHashtable

    The script never overwrites a different file without keeping it. When a file with the same
    name already exists & is different, the existing file is copied to build\Archive\<date> first.
    When the existing file is identical nothing is changed

    The New-PublicFunctions.ps1 & Compare-DattoRMMSpec.ps1 scripts use the newest spec (highest
    version) in the docs folder, so after a download run New-PublicFunctions.ps1 to regenerate the
    functions

.PARAMETER Uri
    Url of the online OpenAPI spec

    Default value: https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM

.PARAMETER ReferencePath
    Uses a local spec file instead of downloading one, helpful for testing or offline use

.PARAMETER Product
    The product name used in the file name

    Default value: DattoRMM

.PARAMETER OutputPath
    The folder to save the spec in

    Default value: the docs folder of the repository

.EXAMPLE
    .\Get-DattoRMMSpec.ps1

    Downloads the online spec & saves it as docs\DattoRMM-<version>.json

.EXAMPLE
    .\Get-DattoRMMSpec.ps1 -ReferencePath .\Datto-RMM.json -Verbose

    Saves a local copy of the spec & shows the progress

.EXAMPLE
    .\Get-DattoRMMSpec.ps1 -WhatIf

    Shows what would be saved without writing any files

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
#Requires -Version 7.0

#Region     [ Parameters ]

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
        [ValidateNotNullOrEmpty()]
        [string]$Uri = 'https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM',

        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        [ValidateNotNullOrEmpty()]
        [string]$ReferencePath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Product = 'DattoRMM',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath = Split-Path -Path $PSScriptRoot -Parent
if (-not $OutputPath) { $OutputPath = Join-Path -Path $RootPath -ChildPath 'docs' }

#EndRegion  [ Prerequisites ]

#Region     [ Download ]

Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting the spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {

    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }

    $Source = $ReferencePath
    $Bytes  = [System.IO.File]::ReadAllBytes($ReferencePath)

}
else {

    $Source = $Uri

    try { $Response = Invoke-WebRequest -Uri $Uri -Method GET -UseBasicParsing -ErrorAction Stop }
    catch { throw "Unable to download the spec from [ $Uri ] - $($_.Exception.Message)" }

    $Bytes = $Response.RawContentStream.ToArray()

}

$Text = [System.Text.Encoding]::UTF8.GetString($Bytes).TrimStart([char]0xFEFF)

#EndRegion  [ Download ]

#Region     [ Validate ]

Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Validating the spec"

if ($Text.TrimStart() -notmatch '^\{') { throw "The spec from [ $Source ] is not a JSON document" }

try { $Spec = $Text | ConvertFrom-Json -AsHashtable -Depth 100 -ErrorAction Stop }
catch { throw "The spec from [ $Source ] is not valid JSON - $($_.Exception.Message)" }

if (-not $Spec['openapi'] -and -not $Spec['swagger']) { throw "The file from [ $Source ] is not an OpenAPI spec, it does not have an openapi or swagger property" }
if (-not $Spec['paths'] -or $Spec['paths'].Count -eq 0) { throw "The spec from [ $Source ] does not have any paths" }
if (-not $Spec['info'] -or -not $Spec['info']['version']) { throw "The spec from [ $Source ] does not have an info.version value" }

# Only the leading version number is used, Datto adds a build number such as 2.0.0 (Build 327_...)
$VersionText = ("$($Spec['info']['version'])").Trim()
$Version     = if ($VersionText -match '^v?(\d+(\.\d+)*)') { $Matches[1] } else { $VersionText -replace '[^A-Za-z0-9._+-]', '_' }

$FileName   = "$Product-$Version.json"
$FilePath   = Join-Path -Path $OutputPath -ChildPath $FileName

# The spec is saved as it was downloaded, without a byte order mark
$Bytes      = [System.Text.UTF8Encoding]::new($false).GetBytes($Text)

#EndRegion  [ Validate ]

#Region     [ Save ]

Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Saving [ $FilePath ]"

$Status      = 'Created'
$ArchiveFile = $null

if (Test-Path -Path $FilePath -PathType Leaf) {

    $Existing = [System.IO.File]::ReadAllBytes($FilePath)

    $Sha        = [System.Security.Cryptography.SHA256]::Create()
    $SameFile   = [System.BitConverter]::ToString($Sha.ComputeHash($Existing)) -eq [System.BitConverter]::ToString($Sha.ComputeHash($Bytes))
    $Sha.Dispose()

    $Status = if ($SameFile) { 'Unchanged' } else { 'Replaced' }

}

if ($Status -eq 'Replaced') {

    # The previous file is kept so that nothing is lost
    $ArchiveFolder  = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')
    $ArchiveFile    = Join-Path -Path $ArchiveFolder -ChildPath $FileName

    if ($PSCmdlet.ShouldProcess($FilePath, "Replace with the new spec (the existing file is copied to [ $ArchiveFile ])")) {
        New-Item -Path $ArchiveFolder -ItemType Directory -Force > $null
        Copy-Item -Path $FilePath -Destination $ArchiveFile -Force
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }
    else { $ArchiveFile = $null }

}
elseif ($Status -eq 'Created') {

    if ($PSCmdlet.ShouldProcess($FilePath, 'Save the spec')) {
        if (-not (Test-Path -Path $OutputPath -PathType Container)) { New-Item -Path $OutputPath -ItemType Directory -Force > $null }
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }

}

#EndRegion  [ Save ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

[PSCustomObject]@{
    Status      = $Status
    Path        = $FilePath
    Product     = $Product
    Version     = $Version
    SpecVersion = $VersionText
    Title       = "$($Spec['info']['title'])"
    Endpoints   = $Spec['paths'].Count
    Source      = $Source
    ArchivePath = $ArchiveFile
}
