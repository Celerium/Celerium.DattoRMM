<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: New-Command.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Generates the public functions from the Datto RMM OpenAPI spec

.DESCRIPTION
    The New-Command.ps1 script reads the Datto RMM OpenAPI 3 json file (docs\DattoRMM-<version>.json)
    and generates a public function for every endpoint in the spec

    - GET endpoints are generated as Get- functions
    - PUT endpoints are generated as New- functions (Datto RMM creates items with PUT)
    - POST & PATCH endpoints are generated as Set- functions (Datto RMM updates items with POST)
    - DELETE endpoints are generated as Remove- functions
    - The $FunctionNameMap table defines the function name of every endpoint. It keeps the function
      names of the hand written 1.x versions of the module & combines endpoints into one function:
        - Set       = the parameter set of the endpoint
        - Default   = the parameter set is the default parameter set of the function
        - Switch    = the parameter set is selected with a switch, such as Get-DattoRMMSystem -RequestRate
        - Selector  = the endpoint is selected with the value of a parameter, such as
                      Get-DattoRMMAccountAlert -AlertType Resolved (see $SelectorMap)
    - The properties of a flat JSON request body are generated as parameters (-Name, -Value, etc.), the
      body can also be sent as a whole with the -Data parameter (parameter set 'Data')
    - Boolean query & body properties are generated as switch parameters (-Muted, -Masked, etc.)
    - Every function gets a -Raw parameter that returns the full response (pageDetails & data) and paged
      endpoints (responses with pageDetails) get an -AllResults parameter

    Every function that is not a read-only GET function is a "write" function. Write functions support
    -WhatIf & -Confirm (ConfirmImpact High)

    The Datto RMM spec has properties whose names only differ by case (OID & oid), so it is read with
    ConvertFrom-Json -AsHashtable which requires PowerShell 7+

    The script never deletes a file. Files in the Public folder that are no longer generated are moved to
    the archive folder (build\Archive\<date>) so nothing is lost

    The script also keeps the following files in sync with the generated functions:
        - Celerium.DattoRMM.psd1 (NestedModules, FunctionsToExport, & AliasesToExport)
        - docs\endpoints.csv (every endpoint in the spec, regardless of method)

.PARAMETER ModuleName
    The name of the module to generate functions for

    Example: Celerium.DattoRMM

.PARAMETER JsonSpec
    Path to the Datto RMM OpenAPI json file

    By default the file in the docs folder is the newest (highest version) DattoRMM-<version>.json file

.PARAMETER GithubPageUri
    Base uri of the GitHub pages site which is used for the help .LINK values

.EXAMPLE
    .\New-Command.ps1

    Regenerates every public function, the module manifest entries, & the endpoints.csv file

.EXAMPLE
    .\New-Command.ps1 -WhatIf

    Shows what would be generated without writing any files

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 7.0

#Region     [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.DattoRMM',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$JsonSpec,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$GithubPageUri = 'https://celerium.github.io/Celerium.DattoRMM'
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath       = Split-Path -Path $PSScriptRoot -Parent
$ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
$PublicPath     = Join-Path -Path $ModulePath -ChildPath 'Public'
$PrivatePath    = Join-Path -Path $ModulePath -ChildPath 'Private'
$ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
$CsvPath        = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'endpoints.csv'
$ArchivePath    = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')

if (-not $JsonSpec) {

    # The newest (highest version) DattoRMM-<version>.json file in the docs folder is used
    $SpecFiles = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'docs') -Filter 'DattoRMM-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^DattoRMM-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($SpecFiles.Count) { $JsonSpec = ($SpecFiles | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName }
    else { $JsonSpec = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'DattoRMM-2.0.0.json' }

}
if (-not (Test-Path -Path $JsonSpec -PathType Leaf)) { throw "The OpenAPI spec was not found at [ $JsonSpec ]" }

$Prefix = 'DattoRMM'

# The function name (& parameter set) of an endpoint, endpoints that use the same function name are combined into one function
# Keeps the function names & switches of the hand written 1.x versions of the module
$FunctionNameMap = @{
    'GET /v2/account'                                       = @{ Name = 'Get-DattoRMMAccount' }
    'GET /v2/account/alerts/open'                           = @{ Name = 'Get-DattoRMMAccountAlert';             Selector = 'Open' }
    'GET /v2/account/alerts/resolved'                       = @{ Name = 'Get-DattoRMMAccountAlert';             Selector = 'Resolved' }
    'GET /v2/account/components'                            = @{ Name = 'Get-DattoRMMAccountComponent' }
    'GET /v2/account/devices'                               = @{ Name = 'Get-DattoRMMAccountDevice' }
    'GET /v2/account/dnet-site-mappings'                    = @{ Name = 'Get-DattoRMMAccountDnetSiteMapping' }
    'GET /v2/account/sites'                                 = @{ Name = 'Get-DattoRMMAccountSite' }
    'GET /v2/account/users'                                 = @{ Name = 'Get-DattoRMMAccountUser' }
    'GET /v2/account/variables'                             = @{ Name = 'Get-DattoRMMAccountVariable' }
    'PUT /v2/account/variable'                              = @{ Name = 'New-DattoRMMAccountVariable' }
    'POST /v2/account/variable/{variableId}'                = @{ Name = 'Set-DattoRMMAccountVariable' }
    'DELETE /v2/account/variable/{variableId}'              = @{ Name = 'Remove-DattoRMMAccountVariable' }
    'GET /v2/activity-logs'                                 = @{ Name = 'Get-DattoRMMActivityLog' }
    'GET /v2/alert/{alertUid}'                              = @{ Name = 'Get-DattoRMMAlert' }
    'POST /v2/alert/{alertUid}/resolve'                     = @{ Name = 'Set-DattoRMMAlert';                    Set = 'Resolve';            Default = $true }
    'POST /v2/alert/{alertUid}/mute'                        = @{ Name = 'Set-DattoRMMAlert';                    Set = 'Mute';               Switch = 'Mute' }
    'POST /v2/alert/{alertUid}/unmute'                      = @{ Name = 'Set-DattoRMMAlert';                    Set = 'Unmute';             Switch = 'Unmute' }
    'GET /v2/audit/device/{deviceUid}'                      = @{ Name = 'Get-DattoRMMAuditDevice';              Set = 'ByDeviceUid';        Default = $true }
    'GET /v2/audit/device/{deviceUid}/software'             = @{ Name = 'Get-DattoRMMAuditDevice';              Set = 'Software';           Switch = 'Software' }
    'GET /v2/audit/device/macAddress/{macAddress}'          = @{ Name = 'Get-DattoRMMAuditDevice';              Set = 'ByMacAddress' }
    'GET /v2/audit/esxihost/{deviceUid}'                    = @{ Name = 'Get-DattoRMMAuditESXI' }
    'GET /v2/audit/printer/{deviceUid}'                     = @{ Name = 'Get-DattoRMMAuditPrint' }
    'GET /v2/device/{deviceUid}'                            = @{ Name = 'Get-DattoRMMDevice';                   Set = 'ByDeviceUid';        Default = $true }
    'GET /v2/device/id/{deviceId}'                          = @{ Name = 'Get-DattoRMMDevice';                   Set = 'ById' }
    'GET /v2/device/macAddress/{macAddress}'                = @{ Name = 'Get-DattoRMMDevice';                   Set = 'ByMacAddress' }
    'GET /v2/device/{deviceUid}/alerts/open'                = @{ Name = 'Get-DattoRMMDeviceAlert';              Selector = 'Open' }
    'GET /v2/device/{deviceUid}/alerts/resolved'            = @{ Name = 'Get-DattoRMMDeviceAlert';              Selector = 'Resolved' }
    'GET /v2/device/{deviceUid}/patches'                    = @{ Name = 'Get-DattoRMMDevicePatch' }
    'GET /v2/device/{deviceUid}/policies/patch-management'  = @{ Name = 'Get-DattoRMMDevicePatchPolicy' }
    'PUT /v2/device/{deviceUid}/quickjob'                   = @{ Name = 'New-DattoRMMDeviceJob' }
    'PUT /v2/device/{deviceUid}/site/{siteUid}'             = @{ Name = 'Move-DattoRMMDevice' }
    'POST /v2/device/{deviceUid}/udf'                       = @{ Name = 'Set-DattoRMMDeviceUDF' }
    'POST /v2/device/{deviceUid}/warranty'                  = @{ Name = 'Set-DattoRMMDeviceWarranty' }
    'GET /v2/filter/default-filters'                        = @{ Name = 'Get-DattoRMMFilter';                   Selector = 'Default' }
    'GET /v2/filter/custom-filters'                         = @{ Name = 'Get-DattoRMMFilter';                   Selector = 'Custom' }
    'GET /v2/job/{jobUid}'                                  = @{ Name = 'Get-DattoRMMJob';                      Set = 'ByJobUid';           Default = $true }
    'GET /v2/job/{jobUid}/components'                       = @{ Name = 'Get-DattoRMMJob';                      Set = 'Component';          Switch = 'Component' }
    'GET /v2/job/{jobUid}/results/{deviceUid}'              = @{ Name = 'Get-DattoRMMJobResult';                Set = 'Result';             Default = $true }
    'GET /v2/job/{jobUid}/results/{deviceUid}/stdout'       = @{ Name = 'Get-DattoRMMJobResult';                Set = 'StdOut';             Switch = 'StdOut' }
    'GET /v2/job/{jobUid}/results/{deviceUid}/stderr'       = @{ Name = 'Get-DattoRMMJobResult';                Set = 'StdErr';             Switch = 'StdErr' }
    'PUT /v2/site'                                          = @{ Name = 'New-DattoRMMSite' }
    'GET /v2/site/{siteUid}'                                = @{ Name = 'Get-DattoRMMSite' }
    'POST /v2/site/{siteUid}'                               = @{ Name = 'Set-DattoRMMSite' }
    'GET /v2/site/{siteUid}/alerts/open'                    = @{ Name = 'Get-DattoRMMSiteAlert';                Selector = 'Open' }
    'GET /v2/site/{siteUid}/alerts/resolved'                = @{ Name = 'Get-DattoRMMSiteAlert';                Selector = 'Resolved' }
    'GET /v2/site/{siteUid}/devices'                        = @{ Name = 'Get-DattoRMMSiteDevice';               Set = 'Device';             Default = $true }
    'GET /v2/site/{siteUid}/devices/network-interface'      = @{ Name = 'Get-DattoRMMSiteDevice';               Set = 'NetworkInterface';   Switch = 'NetworkInterface' }
    'GET /v2/site/{siteUid}/filters'                        = @{ Name = 'Get-DattoRMMSiteFilter' }
    'GET /v2/site/{siteUid}/patches'                        = @{ Name = 'Get-DattoRMMSitePatch' }
    'GET /v2/site/{siteUid}/settings'                       = @{ Name = 'Get-DattoRMMSiteSetting' }
    'POST /v2/site/{siteUid}/settings/proxy'                = @{ Name = 'Set-DattoRMMSiteProxy' }
    'DELETE /v2/site/{siteUid}/settings/proxy'              = @{ Name = 'Remove-DattoRMMSiteProxy' }
    'GET /v2/site/{siteUid}/variables'                      = @{ Name = 'Get-DattoRMMSiteVariable' }
    'PUT /v2/site/{siteUid}/variable'                       = @{ Name = 'New-DattoRMMSiteVariable' }
    'POST /v2/site/{siteUid}/variable/{variableId}'         = @{ Name = 'Set-DattoRMMSiteVariable' }
    'DELETE /v2/site/{siteUid}/variable/{variableId}'       = @{ Name = 'Remove-DattoRMMSiteVariable' }
    'GET /v2/system/status'                                 = @{ Name = 'Get-DattoRMMSystem';                   Set = 'Status';             Switch = 'Status';      Default = $true }
    'GET /v2/system/request_rate'                           = @{ Name = 'Get-DattoRMMSystem';                   Set = 'RequestRate';        Switch = 'RequestRate' }
    'GET /v2/system/pagination'                             = @{ Name = 'Get-DattoRMMSystem';                   Set = 'Pagination';         Switch = 'Pagination' }
    'POST /v2/user/resetApiKeys'                            = @{ Name = 'Reset-DattoRMMUserApiKey' }
}

# Functions where the value of a parameter selects the endpoint (the 1.x -AlertType & -FilterType parameters)
# All = $true adds an 'All' value that requests every endpoint of the function, one after the other
$SelectorMap = @{
    'Get-DattoRMMAccountAlert'  = @{ Parameter = 'AlertType';   Default = 'Open';       All = $true;    Help = 'Defines which alerts are returned' }
    'Get-DattoRMMDeviceAlert'   = @{ Parameter = 'AlertType';   Default = 'Open';       All = $true;    Help = 'Defines which alerts are returned' }
    'Get-DattoRMMSiteAlert'     = @{ Parameter = 'AlertType';   Default = 'Open';       All = $true;    Help = 'Defines which alerts are returned' }
    'Get-DattoRMMFilter'        = @{ Parameter = 'FilterType';  Default = 'Default';    All = $true;    Help = 'Defines which device filters are returned' }
}

# Function aliases that keep the names of older functions working
$FunctionAliasMap = @{}

# PowerShell parameter names for API names that can not be used as is, key = function|api name
$ParameterNameMap = @{
    'Set-DattoRMMSiteProxy|host'    = 'ProxyHost'
}

# Parameter aliases that keep the parameter names of older functions working, key = function|parameter
$ParameterAliasMap = @{
    'New-DattoRMMSite|Notes'        = @('Note')
    'Set-DattoRMMSite|Notes'        = @('Note')
}

# PowerShell types for parameters that the spec only describes as a string, key = api name
$ParameterTypeMap = @{
    'from'      = '[datetime]'
    'until'     = '[datetime]'
}

# Descriptions for parameters that the spec does not describe, key = api name
$ParameterHelpMap = @{
    'page'                  = 'Defines the page number to return, the first page is page 0'
    'max'                   = 'Defines the number of items to return with each page, by default the maximum page size of the account is used'
    'muted'                 = 'Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)'
    'installStatus'         = 'Returns only the patches with the defined install status'
    'deviceUid'             = 'The UID of the device'
    'deviceId'              = 'The ID of the device'
    'siteUid'               = 'The UID of the site'
    'alertUid'              = 'The UID of the alert'
    'jobUid'                = 'The UID of the job'
    'variableId'            = 'The ID of the variable'
    'macAddress'            = 'The MAC address of the device in the format XXXXXXXXXXXX'
    'filterId'              = 'Returns only the devices that match the defined device filter'
    'name'                  = 'The name of the item'
    'value'                 = 'The value of the variable'
    'masked'                = 'Masks (hides) the value of the variable'
    'description'           = 'The description of the site'
    'notes'                 = 'The notes of the site'
    'onDemand'              = 'Creates an on-demand site'
    'splashtopAutoInstall'  = 'Installs Splashtop automatically on the devices of the site'
    'host'                  = 'The host name or IP address of the proxy server'
    'port'                  = 'The port of the proxy server'
    'type'                  = 'The type of proxy server'
    'username'              = 'The user name that is used to authenticate with the proxy server'
    'password'              = 'The password that is used to authenticate with the proxy server'
    'jobName'               = 'The name of the quick job'
    'warrantyDate'          = 'The warranty expiration date in the format yyyy-MM-dd, an empty value removes the warranty date'
}

# Extra description lines for functions that need more information than the spec provides
$DescriptionMap = @{
    'Reset-DattoRMMUserApiKey'  = 'The current API keys stop working immediately. The new keys are returned & must be added with Add-DattoRMMAPIKey before any other request can be made'
    'New-DattoRMMDeviceJob'     = 'The quick job runs the defined component on the device'
    'Set-DattoRMMDeviceUDF'     = "Every user defined field has its own parameter (-Udf1, -Udf2, etc.) in the 'Fields' parameter set, or the fields are sent as a whole with the -Data parameter (or from the pipeline) in the 'Data' parameter set, such as -Data @{ udf1 = 'Value' }. A field with an empty value is cleared & fields that are not sent keep their current value. At least one field must be defined"
    'Get-DattoRMMActivityLog'   = 'By default the API returns the activity logs of the last 15 minutes, use -From & -Until to define another time range'
}

# Sample request bodies for the help examples of functions with a -Data parameter, key = function
$ExampleDataMap = @{
    'Set-DattoRMMDeviceUDF'     = "@{ udf1 = 'Example' }"
}

# Functions whose flat request body is always generated as parameters, regardless of $MaxBodyParameters, key = function
#   - SetName       = the parameter set of the body parameters, the whole body can always be sent with -Data in the 'Data' parameter set
#   - RequireField  = at least one body parameter (or -Data) must be defined, otherwise the function throws an error
#   - Example       = the body parameters that are used in the help examples
$BodyParameterSetMap = @{
    'Set-DattoRMMDeviceUDF'     = @{ SetName = 'Fields'; RequireField = $true; Example = "-Udf1 'Example' -Udf2 ''" }
}

# Descriptions for API parameter names that match a pattern, {1} is replaced by the first regex group
$ParameterHelpPatternMap = [ordered]@{
    '^udf(\d+)$'            = 'The value of user defined field {1}, an empty value clears the field'
}

# Public functions that are used by the example scripts
$ExampleMap = @{
    'Get-DattoRMMAccount'           = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMAccountAlert'      = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMAccountComponent'  = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMAccountDevice'     = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMAccountUser'       = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMAccountVariable'   = 'Invoke-ExampleDattoRMMAccount'
    'Get-DattoRMMSite'              = 'Invoke-DeviceInventoryExample'
    'Get-DattoRMMAccountSite'       = 'Invoke-DeviceInventoryExample'
    'Get-DattoRMMSiteDevice'        = 'Invoke-DeviceInventoryExample'
    'Get-DattoRMMSiteAlert'         = 'Invoke-DeviceInventoryExample'
    'Get-DattoRMMActivityLog'       = 'Invoke-ExampleDattoRMMActivityLog'
}

# Flat request bodies with more properties than this are sent with the -Data parameter (udf1 - udf300)
$MaxBodyParameters = 25

$CommonParameters = 'Verbose','Debug','ErrorAction','WarningAction','InformationAction','ErrorVariable','WarningVariable','InformationVariable','OutVariable','OutBuffer','PipelineVariable','ProgressAction','WhatIf','Confirm','AllResults','Raw','OutFile','Data'
$AutomaticVariables = 'Input','Args','This','Error','Host','Home','Pid','Pwd','Event','Sender','Matches','Profile','ForEach','Switch','PSItem','Null','True','False','Headers'

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-PascalCase {
    param ([string]$Text)
    $Parts = $Text -split '[^A-Za-z0-9]+' | Where-Object { $_ }
    -join ($Parts | ForEach-Object { $_.Substring(0,1).ToUpper() + $_.Substring(1) })
}

function ConvertTo-HelpText {
    param ([string]$Text)

    if (-not $Text) { return '' }

    $Text = $Text -replace '(?i)<br\s*/?>', "`n"
    $Text = $Text -replace '(?i)</?(p|li|ul|ol|div|h\d|pre|table|tr|thead|tbody)(\s[^>]*)?/?>', "`n"
    $Text = $Text -replace '(?i)</?(b|i|u|a|span|code|strong|em|td|th)(\s[^>]*)?/?>', ''
    $Text = $Text -replace '&nbsp;', ' ' -replace '&lt;', '<' -replace '&gt;', '>' -replace '&quot;', '"' -replace '&#39;', "'" -replace '&amp;', '&'
    $Text = $Text -replace '[‘’]', "'" -replace '[“”]', '"' -replace '[–—]', '-' -replace '…', '...'
    $Text = $Text -replace '[^\x00-\x7F]', '?'
    $Text = $Text -replace '#>', '# >' -replace '<#', '< #'
    $Text = $Text -replace '`', "'"
    $Text = $Text -replace "`r", ''

    $Lines = foreach ($Line in ($Text -split "`n")) {
        $Line = $Line.Trim() -replace '\s{2,}', ' '
        # A leading .WORD would be read as a help keyword
        $Line -replace '^\.(?=[A-Za-z])', 'Note: .'
    }

    $Result = New-Object System.Collections.Generic.List[string]
    foreach ($Line in $Lines) {
        if ($Line -eq '' -and ($Result.Count -eq 0 -or $Result[$Result.Count - 1] -eq '')) { continue }
        $Result.Add($Line)
    }
    while ($Result.Count -gt 0 -and $Result[$Result.Count - 1] -eq '') { $Result.RemoveAt($Result.Count - 1) }

    return ($Result -join "`n")
}

function Format-HelpBlock {
    param ([string]$Text, [int]$Indent = 8)
    $Pad = ' ' * $Indent
    (($Text -split "`n") | ForEach-Object { if ($_ -eq '') { '' } else { $Pad + $_ } }) -join "`n"
}

function ConvertTo-CategoryName {
    # The tags of the Datto RMM spec are paths such as /v2/activity-logs
    param ([string]$Tag)

    return (ConvertTo-PascalCase -Text ($Tag -replace '^/?v\d+/', ''))
}

function ConvertTo-FunctionNoun {
    param (
        [string]$Path,
        [bool]$InlineParameters
    )

    $Segments = $Path.Trim('/') -split '/'

    $Parts  = [System.Collections.Generic.List[string]]::new()

    $Last   = $Segments.Count - 1
    $Index  = 0
    $Previous = ''

    foreach ($Segment in $Segments) {

        if ($Segment -match '^\{(.+)\}$') {

            $ParamName = $Matches[1]
            if ($Index -eq $Last -or $InlineParameters) {
                if ($ParamName -match '(?i)^(.*[_-])?(id|fk)$' -and $Index -eq $Last) { $Parts.Add('ById') }
                else { $Parts.Add('By' + (ConvertTo-PascalCase -Text $ParamName)) }
            }

        }
        elseif ($Segment -match '^v\d+$' -and $Index -eq 0) { }
        else {

            $Pascal = ConvertTo-PascalCase -Text ($Segment -creplace '^get(?=[A-Z])', '')
            if ($Pascal -and $Pascal -ne $Previous) { $Parts.Add($Pascal) }
            $Previous = $Pascal

        }

        $Index++

    }

    return ($Parts -join '')
}

function Get-SampleValue {
    param ($Parameter)

    if ($Parameter.Enum) { return "'$($Parameter.Enum[0])'" }

    switch -Regex ($Parameter.PsType) {
        '^\[bool'       { return '$true' }
        '^\[(System\.Nullable\[)?int64'      { return '12345' }
        '^\[double'     { return '1' }
        '^\[datetime'   { return "'2026-01-01T00:00:00Z'" }
        '^\[hashtable'  { return '@{}' }
        '^\[object'     { return '@{}' }
    }

    if ($Parameter.ApiName -match '(?i)uid$') { return "'00000000-0000-0000-0000-000000000000'" }
    if ($Parameter.ApiName -match '(?i)macAddress') { return "'001122334455'" }
    if ($Parameter.ApiName -match '(?i)date') { return "'2027-01-01'" }
    if ($Parameter.ApiName -match '(?i)id(s)?$') { return "'1234567890'" }

    return "'Example'"
}

function Get-OrdinalSortedItem {
    # Culture independent sorting so that Windows, Linux, & macOS generate identical files
    param (
        [object[]]$Items,
        [scriptblock]$Key = { $_ }
    )

    if ($Items.Count -le 1) { return $Items }

    $Keys   = [string[]]@($Items | ForEach-Object { "$(& $Key)" })
    $Order  = [int[]]@(0..($Items.Count - 1))
    [System.Array]::Sort($Keys, $Order, [System.StringComparer]::Ordinal)

    return @($Order | ForEach-Object { $Items[$_] })
}

function Resolve-SchemaRef {
    # Follows a $ref (such as #/components/schemas/Device) to the object it points to
    param ($Schema)

    $Depth = 0
    while ($Schema -and $Schema -is [System.Collections.IDictionary] -and $Schema.Contains('$ref') -and $Depth -lt 10) {

        $Target = $Spec
        foreach ($Part in ($Schema['$ref'] -replace '^#/', '' -split '/')) {
            if ($Target -is [System.Collections.IDictionary] -and $Target.Contains($Part)) { $Target = $Target[$Part] } else { return $null }
        }

        $Schema = $Target
        $Depth++

    }

    return $Schema
}

function Get-RequestBody {
    # Returns the json schema of the request body of an operation
    param ($Operation)

    $Body = Resolve-SchemaRef -Schema $Operation.requestBody
    if (-not $Body) { return $null }

    $Content = $Body.content
    $Media   = if ($Content -and $Content.Contains('application/json')) { $Content['application/json'] } elseif ($Content -and $Content.Count) { $Content[@($Content.Keys)[0]] }

    return [PSCustomObject]@{
        Required    = [bool]$Body.required
        Description = $Body.description
        Schema      = Resolve-SchemaRef -Schema $Media.schema
    }
}

function Test-PagedResponse {
    # Paged endpoints return the pageDetails property next to the data, such as { pageDetails, sites }
    param ($Operation)

    $Success = $Operation.responses['200']
    if (-not $Success -or -not $Success.content) { return $false }

    foreach ($Media in $Success.content.Values) {
        $Schema = Resolve-SchemaRef -Schema $Media.schema
        if ($Schema -and $Schema.properties -and $Schema.properties.Contains('pageDetails')) { return $true }
    }

    return $false
}

function Get-BodyHelp {
    # Lists the top level properties of a request body so that the -Data parameter is documented
    param ($Body)

    $Schema = $Body.Schema
    $Lines  = [System.Collections.Generic.List[string]]::new()

    if ($Schema -and $Schema.properties) {

        $Names = @($Schema.properties.Keys)
        if ($Names.Count -gt 30) {
            $Lines.Add("- $($Names.Count) properties ($($Names[0]) - $($Names[$Names.Count - 1]))")
        }
        else {
            foreach ($Name in $Names) {

                $Property   = Resolve-SchemaRef -Schema $Schema.properties[$Name]
                $Type       = if ($Property.type) { $Property.type } elseif ($Property.properties) { 'object' } else { 'any' }
                $Text       = (ConvertTo-HelpText -Text $Property.description) -split "`n" | Select-Object -First 1
                if ($Text.Length -gt 160) { $Text = $Text.Substring(0, 157) + '...' }

                $Lines.Add("- $Name ($Type)$(if ($Text) { ' - ' + $Text })")

            }
        }

    }

    return ($Lines -join "`n")
}

function Get-WriteVerb {
    # Datto RMM creates items with PUT & updates items with POST
    param (
        [string]$Method
    )

    switch ($Method) {
        'PUT'       { return 'New' }
        'DELETE'    { return 'Remove' }
        default     { return 'Set' }
    }
}

function ConvertTo-PsType {
    # Converts an OpenAPI schema type to a PowerShell type
    param ($Schema)

    $Type   = $Schema.type
    $Format = $Schema.format
    $Items  = Resolve-SchemaRef -Schema $Schema.items

    switch ($Type) {
        'integer'   { return '[int64]' }
        'number'    { return '[double]' }
        'boolean'   { return '[switch]' }
        'object'    { return '[hashtable]' }
        'array'     {
            switch ($Items.type) {
                'integer'   { return '[int64[]]' }
                'number'    { return '[double[]]' }
                'boolean'   { return '[bool[]]' }
                default     { return '[string[]]' }
            }
        }
        default     {
            # A referenced object schema (such as ProxySettings) does not always have a type
            if (-not $Type -and ($Schema.properties -or $Schema.allOf)) { return '[hashtable]' }
            if ($Format -eq 'date-time') { return '[datetime]' } else { return '[string]' }
        }
    }
}

function Get-SchemaEnum {
    param ($Schema)

    $Items  = Resolve-SchemaRef -Schema $Schema.items
    $Enum   = if ($Schema.type -eq 'array') { $Items.enum } else { $Schema.enum }
    $Enum   = @($Enum | Where-Object { $null -ne $_ } | ForEach-Object { "$_" } | Select-Object -Unique)
    if ($Enum.Count -gt 0 -and ($Enum | Where-Object { $_ -match "[\r\n]" })) { $Enum = @() }

    return ,$Enum
}

function Test-FlatBody {
    # A request body is generated as parameters when it is an object with simple properties, an object property is a [hashtable] parameter
    param ($Body, [switch]$IgnoreMax)

    $Schema = $Body.Schema
    if (-not $Schema -or -not $Schema.properties -or $Schema.properties.Count -eq 0) { return $false }
    if ($Schema.properties.Count -gt $MaxBodyParameters -and -not $IgnoreMax) { return $false }

    foreach ($Name in $Schema.properties.Keys) {
        $Property = Resolve-SchemaRef -Schema $Schema.properties[$Name]
        if ((ConvertTo-PsType -Schema $Property) -eq '[hashtable]') { continue }
        if ($Property.type -notin 'string', 'integer', 'number', 'boolean', 'array') { return $false }
        if ($Property.type -eq 'array' -and (Resolve-SchemaRef -Schema $Property.items).type -notin 'string', 'integer', 'number', 'boolean') { return $false }
    }

    return $true
}

function Get-ParameterName {
    # The PowerShell name of an API parameter
    param ([string]$FunctionName, [string]$ApiName, [string]$In)

    if ($ParameterNameMap.ContainsKey("$FunctionName|$ApiName")) { return $ParameterNameMap["$FunctionName|$ApiName"] }

    $Name = ConvertTo-PascalCase -Text $ApiName
    if ($In -ne 'path' -and ($CommonParameters -contains $Name -or $AutomaticVariables -contains $Name)) { $Name = $Name + 'Value' }

    return $Name
}

function Get-ParameterModel {
    param (
        $Operation,
        [string]$Path,
        [string]$FunctionName
    )

    $Parameters = [System.Collections.Generic.List[object]]::new()

    foreach ($Parameter in @($Operation.parameters)) {

        $Parameter = Resolve-SchemaRef -Schema $Parameter
        if ($null -eq $Parameter) { continue }

        $ApiName    = $Parameter.name
        $In         = $Parameter.in
        $Schema     = Resolve-SchemaRef -Schema $Parameter.schema

        $Name   = Get-ParameterName -FunctionName $FunctionName -ApiName $ApiName -In $In

        $PsType = ConvertTo-PsType -Schema $Schema
        if ($ParameterTypeMap.ContainsKey($ApiName) -and $PsType -eq '[string]') { $PsType = $ParameterTypeMap[$ApiName] }
        $Enum   = Get-SchemaEnum -Schema $Schema

        $Min = $Schema.minimum
        $Max = $Schema.maximum
        $UseRange = ($PsType -in '[int64]','[int64[]]') -and ($null -ne $Min) -and ($null -ne $Max) -and ("$Min" -match '^-?\d+$') -and ("$Max" -match '^-?\d+$')

        $Description = ConvertTo-HelpText -Text $Parameter.description
        if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
        if (-not $Description) { $Description = "Defines the $ApiName value" }
        if ($PsType -eq '[datetime]' -and $In -eq 'query') { $Description += "`n`nThe date is converted to UTC & sent in the format yyyy-MM-ddTHH:mm:ssZ" }
        if ($null -ne $Schema.default -and "$($Schema.default)" -ne '') { $Description += "`n`nDefault value: $($Schema.default)" }

        $Parameters.Add([PSCustomObject]@{
            Name        = $Name
            ApiName     = $ApiName
            In          = $In
            PsType      = $PsType
            Mandatory   = ($In -eq 'path') -or ($Parameter.required -eq $true)
            Enum        = $Enum
            Range       = if ($UseRange) { @($Min, $Max) } else { $null }
            Description = $Description
        })

    }

    $RequestBody    = Get-RequestBody -Operation $Operation
    $FlatBody       = $RequestBody -and (Test-FlatBody -Body $RequestBody -IgnoreMax:($BodyParameterSetMap.ContainsKey($FunctionName)))

    if ($FlatBody) {

        # Every property of a flat request body is a parameter
        $Required = @($RequestBody.Schema.required)

        foreach ($ApiName in @($RequestBody.Schema.properties.Keys)) {

            $Property       = Resolve-SchemaRef -Schema $RequestBody.Schema.properties[$ApiName]
            $Description    = ConvertTo-HelpText -Text $Property.description
            if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
            if (-not $Description) {
                foreach ($Pattern in $ParameterHelpPatternMap.Keys) {
                    if ($ApiName -match $Pattern) { $Description = $ParameterHelpPatternMap[$Pattern].Replace('{1}', $Matches[1]); break }
                }
            }
            if (-not $Description) { $Description = "Defines the $ApiName property of the request body" }

            $PsType = ConvertTo-PsType -Schema $Property

            # An object property is documented with its own properties
            if ($PsType -eq '[hashtable]') {
                $Nested = Get-BodyHelp -Body ([PSCustomObject]@{ Schema = $Property })
                $Description += "`n`nAccepts a hashtable"
                if ($Nested) { $Description += " with the following properties:`n$Nested" }
            }

            $Parameters.Add([PSCustomObject]@{
                Name        = Get-ParameterName -FunctionName $FunctionName -ApiName $ApiName -In 'body'
                ApiName     = $ApiName
                In          = 'body'
                PsType      = $PsType
                Mandatory   = ($Required -contains $ApiName) -and $PsType -ne '[switch]'
                Enum        = Get-SchemaEnum -Schema $Property
                Range       = $null
                Description = $Description
            })

        }

    }
    elseif ($RequestBody) {

        $Description = "Defines the request body. Accepts a hashtable, an object, or a JSON string"
        $BodyDescription = ConvertTo-HelpText -Text $RequestBody.Description
        if ($BodyDescription) { $Description += "`n`n$BodyDescription" }
        $BodyHelp = Get-BodyHelp -Body $RequestBody
        if ($BodyHelp) { $Description += "`n`nBody properties:`n$BodyHelp" }

        $Parameters.Add([PSCustomObject]@{
            Name        = 'Data'
            ApiName     = $null
            In          = 'data'
            PsType      = '[object]'
            # A write request without a body changes nothing
            Mandatory   = $true
            Enum        = @()
            Range       = $null
            Description = $Description
        })

    }

    # A path parameter that the spec does not declare
    foreach ($PathName in ([regex]::Matches($Path, '\{([^}]+)\}') | ForEach-Object { $_.Groups[1].Value })) {
        if (-not ($Parameters | Where-Object { $_.In -eq 'path' -and $_.ApiName -eq $PathName })) {
            $Parameters.Add([PSCustomObject]@{
                Name        = ConvertTo-PascalCase -Text $PathName
                ApiName     = $PathName
                In          = 'path'
                PsType      = '[string]'
                Mandatory   = $true
                Enum        = @()
                Range       = $null
                Description = if ($ParameterHelpMap.ContainsKey($PathName)) { $ParameterHelpMap[$PathName] } else { "Defines the $PathName value" }
            })
        }
    }

    $PathParameters = @($Parameters | Where-Object In -eq 'path')

    # A query or body parameter that shares its name with a path parameter is renamed
    foreach ($Parameter in ($Parameters | Where-Object { $_.In -ne 'path' })) {
        if ($PathParameters | Where-Object { $_.Name -ieq $Parameter.Name }) { $Parameter.Name = $Parameter.Name + 'Filter' }
    }

    $Header     = @($Parameters | Where-Object In -eq 'header')
    $Body       = @($Parameters | Where-Object { $_.In -in 'body', 'data' })
    $Query      = @($Parameters | Where-Object In -eq 'query')

    return [PSCustomObject]@{
        PathParameters      = $PathParameters
        HeaderParameters    = $Header
        BodyParameters      = $Body
        QueryParameters     = $Query
        FlatBody            = [bool]$FlatBody
        HasPaging           = Test-PagedResponse -Operation $Operation
        HasPage             = [bool]($Query | Where-Object { $_.ApiName -eq 'page' -and $_.PsType -eq '[int64]' })
        HasMax              = [bool]($Query | Where-Object { $_.ApiName -eq 'max' })
        RenamedParameters   = @($Query | Where-Object { ($_.Name.Substring(0,1).ToLowerInvariant() + $_.Name.Substring(1)) -cne $_.ApiName })
        OrderedParameters   = @(
                                $PathParameters
                                $Header | Where-Object Mandatory
                                $Body | Where-Object Mandatory
                                $Query | Where-Object Mandatory
                                $Body | Where-Object { -not $_.Mandatory }
                                $Query | Where-Object { -not $_.Mandatory }
                                $Header | Where-Object { -not $_.Mandatory }
                            ) | Where-Object { $_ }
    }
}

function Get-MemberCode {
    # Creates the code that builds the request for one endpoint of a function
    param (
        $Member,
        [string]$Pad,
        [string[]]$ExtraExclude = @(),
        [bool]$DataSet = $false,
        [bool]$RequireField = $false
    )

    $Model      = $Member.Model
    $Endpoint   = $Member.Endpoint
    $Lines      = [System.Collections.Generic.List[string]]::new()

    $UriTemplate = $Endpoint.Path
    foreach ($PathParameter in $Model.PathParameters) {
        $UriTemplate = $UriTemplate.Replace("{$($PathParameter.ApiName)}", "`$([System.Uri]::EscapeDataString(`$$($PathParameter.Name)))")
    }
    $Lines.Add("$Pad`$ResourceUri = `"$UriTemplate`"")

    $ExcludeNames = @(@($Model.PathParameters + $Model.HeaderParameters + $Model.BodyParameters | ForEach-Object { $_.Name }) + $ExtraExclude | Where-Object { $_ } | Select-Object -Unique | ForEach-Object { "'$_'" })
    if ($DataSet -and $ExcludeNames -notcontains "'Data'") { $ExcludeNames += "'Data'" }
    $UriCall = "$Pad`$UriParameters = Get-$($Prefix)UriParameter -BoundParameter `$PSBoundParameters"
    if ($ExcludeNames.Count) { $UriCall += " -Exclude $($ExcludeNames -join ', ')" }
    if ($Model.RenamedParameters.Count) {
        $UriCall += " -NameMap @{ $(($Model.RenamedParameters | ForEach-Object { "'$($_.Name)' = '$($_.ApiName)'" }) -join '; ') }"
    }
    $Lines.Add($UriCall)

    foreach ($HeaderParameter in $Model.HeaderParameters) {
        $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('$($HeaderParameter.Name)')) { `$RequestHeaders['$($HeaderParameter.ApiName)'] = `$$($HeaderParameter.Name) }")
    }

    $BodyLines = foreach ($BodyParameter in $Model.BodyParameters) {
        if ($BodyParameter.In -eq 'data') {
            "if (`$PSBoundParameters.ContainsKey('Data')) { `$HasData = `$true; `$RequestData = `$Data }"
        }
        elseif ($BodyParameter.PsType -eq '[switch]') {
            "if (`$PSBoundParameters.ContainsKey('$($BodyParameter.Name)')) { `$HasData = `$true; `$RequestData['$($BodyParameter.ApiName)'] = `$$($BodyParameter.Name).IsPresent }"
        }
        else {
            "if (`$PSBoundParameters.ContainsKey('$($BodyParameter.Name)')) { `$HasData = `$true; `$RequestData['$($BodyParameter.ApiName)'] = `$$($BodyParameter.Name) }"
        }
    }

    if ($DataSet) {
        # The request body is either built from the parameters or sent as a whole with -Data
        $Lines.Add("${Pad}if (`$PSCmdlet.ParameterSetName -eq 'Data') { `$HasData = `$true; `$RequestData = `$Data }")
        $Lines.Add("${Pad}else {")
        foreach ($Line in $BodyLines) { $Lines.Add("$Pad    $Line") }
        $Lines.Add("${Pad}}")
    }
    else {
        foreach ($Line in $BodyLines) { $Lines.Add("$Pad$Line") }
    }

    if ($RequireField) {
        # A request without a field would change nothing
        $FieldNames = @($Model.BodyParameters | Where-Object { $_.In -eq 'body' } | Select-Object -First 2 | ForEach-Object { "-$($_.Name)" })
        $Lines.Add("${Pad}if (-not `$HasData) { throw `"[ `$FunctionName ] - Define at least one field parameter (such as $($FieldNames -join ', ')) or the -Data parameter`" }")
    }

    return $Lines
}

#EndRegion  [ Helper Functions ]

#Region     [ Read Spec ]

Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Reading OpenAPI spec"

$Spec = Get-Content -Path $JsonSpec -Raw | ConvertFrom-Json -AsHashtable -Depth 100

# Private functions, they can not be reused as public function names
$PrivateFiles       = @(Get-OrdinalSortedItem -Items @(Get-ChildItem -Path $PrivatePath -Filter '*.ps1' -Recurse) -Key { $_.FullName -replace '\\', '/' })
$PrivateFunctions   = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) { [PSCustomObject]@{ Name = $Function.Name; File = $File } }
}

$Endpoints      = [System.Collections.Generic.List[object]]::new()
$HeadEndpoints  = [System.Collections.Generic.List[object]]::new()

foreach ($Path in (Get-OrdinalSortedItem -Items @($Spec.paths.Keys))) {
    foreach ($Method in 'get','post','put','patch','delete','head') {

        $Operation = $Spec.paths[$Path][$Method]
        if (-not $Operation) { continue }

        $Tag        = if ($Operation.tags) { @($Operation.tags)[0] } else { 'Other' }
        $Summary    = ((ConvertTo-HelpText -Text $Operation.summary) -split "`n")[0]

        if ($Method -eq 'head') {
            $HeadEndpoints.Add([PSCustomObject]@{ Path = $Path; Method = 'HEAD'; Category = ConvertTo-CategoryName -Tag $Tag; Summary = $Summary })
            continue
        }

        $IsWrite = $Method -ne 'get'
        $Verb    = if ($IsWrite) { Get-WriteVerb -Method $Method.ToUpper() } else { 'Get' }

        $Endpoints.Add([PSCustomObject]@{
            Path        = $Path
            Method      = $Method.ToUpper()
            Operation   = $Operation
            Tag         = $Tag
            Category    = ConvertTo-CategoryName -Tag $Tag
            Summary     = $Summary
            IsWrite     = $IsWrite
            Verb        = $Verb
            Function    = $null
            SetName     = $null
            Switch      = $null
            Selector    = $null
            IsDefault   = $false
            Mapped      = $false
            Model       = $null
        })

    }
}

#EndRegion  [ Read Spec ]

#Region     [ Function Names ]

Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Creating unique function names"

$Reserved = @($PrivateFunctions.Name)

foreach ($Endpoint in $Endpoints) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $false) }

# Paths that only differ by a path parameter need the parameter in the name
$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $true) }
}

# Different methods with the same verb (such as POST & PATCH) need the method in the name
$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    if (($Group.Group.Method | Select-Object -Unique).Count -gt 1) {
        foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text $Endpoint.Method.ToLowerInvariant()) }
    }
}

$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text ($Endpoint.Tag -replace '^/?v\d+/', '')) }
}

#EndRegion  [ Function Names ]

#Region     [ Combine Endpoints ]

Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Combining endpoints"

# Endpoints in the name map use the defined function name & parameter set
foreach ($Endpoint in $Endpoints) {
    $Key = "$($Endpoint.Method) $($Endpoint.Path)"
    if ($FunctionNameMap.ContainsKey($Key)) {
        $Entry              = $FunctionNameMap[$Key]
        $Endpoint.Function  = $Entry.Name
        $Endpoint.SetName   = $Entry.Set
        $Endpoint.Switch    = $Entry.Switch
        $Endpoint.Selector  = $Entry.Selector
        $Endpoint.IsDefault = [bool]$Entry.Default
        $Endpoint.Mapped    = $true
    }
    else { Write-Warning "The endpoint [ $Key ] is not in the function name map, the name [ $($Endpoint.Function) ] is used" }
}

$Duplicates = $Endpoints | Where-Object { -not $_.Mapped } | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
if ($Duplicates) { throw "Unable to create unique function names for [ $($Duplicates.Name -join ', ') ]" }

# Any other endpoint is combined with its single item endpoint, such as /things & /things/{id}
foreach ($Endpoint in ($Endpoints | Where-Object { -not $_.Mapped -and $_.Path -notmatch '\}$' })) {

    $Child = $Endpoints | Where-Object {
        -not $_.Mapped -and -not $_.SetName -and $_.Path -match '^(?<parent>.+)/\{[^/{}]+\}$' -and $Matches['parent'] -eq $Endpoint.Path -and
        $_.Method -eq $Endpoint.Method -and $_.Category -eq $Endpoint.Category -and -not $_.IsWrite
    } | Select-Object -First 1

    if ($Child) {
        $Child.Function     = $Endpoint.Function
        $Child.SetName      = 'ById'
        $Endpoint.SetName   = 'List'
        $Endpoint.IsDefault = $true
    }

}

foreach ($Endpoint in $Endpoints) {
    $Endpoint.Model = Get-ParameterModel -Operation $Endpoint.Operation -Path $Endpoint.Path -FunctionName $Endpoint.Function
}

$Units = [System.Collections.Generic.List[object]]::new()

foreach ($Group in ($Endpoints | Group-Object -Property Function)) {

    $FunctionName   = $Group.Name
    $Selector       = $SelectorMap[$FunctionName]
    $Members        = @($Group.Group | Sort-Object -Stable -Property { if ($_.IsDefault -or ($Selector -and $_.Selector -eq $Selector.Default)) { 0 } else { 1 } }, { $_.Path })

    if ($Members.Count -gt 1 -and $Selector) {

        if ($Members | Where-Object { -not $_.Selector }) { throw "Every endpoint of [ $FunctionName ] needs a selector value" }
        if (-not ($Members | Where-Object { $_.Selector -eq $Selector.Default })) { throw "The default selector value of [ $FunctionName ] is not used by an endpoint" }
        $Signatures = @($Members | ForEach-Object { (@($_.Model.OrderedParameters | ForEach-Object { "$($_.Name)|$($_.In)|$($_.PsType)" }) -join ',') + "|$($_.Model.HasPaging)" } | Select-Object -Unique)
        if ($Signatures.Count -ne 1) { throw "The endpoints of the selector function [ $FunctionName ] do not have the same parameters" }

    }
    elseif ($Members.Count -gt 1) {

        if ($Members | Where-Object { -not $_.SetName }) { throw "Every endpoint of [ $FunctionName ] needs a parameter set name" }
        if (($Members.SetName | Select-Object -Unique).Count -ne $Members.Count) { throw "The parameter set names of [ $FunctionName ] are not unique" }
        if (@($Members | Where-Object IsDefault).Count -ne 1) { throw "The combined function [ $FunctionName ] needs exactly one default parameter set" }
        if (($Members.Method | Select-Object -Unique).Count -gt 1) { throw "The endpoints of [ $FunctionName ] use different methods" }

    }
    else {
        $Members[0].SetName     = $null
        $Members[0].Switch      = $null
        $Members[0].Selector    = $null
        $Selector               = $null
    }

    if ($FunctionName -in $Reserved) { throw "The function name [ $FunctionName ] is already used by a private function" }

    # A single write endpoint with a flat body can also send the body as a whole with -Data
    $DataSet = ($Members.Count -eq 1) -and $Members[0].Model.FlatBody

    $Units.Add([PSCustomObject]@{
        Function    = $FunctionName
        Method      = $Members[0].Method
        Category    = $Members[0].Category
        IsWrite     = $Members[0].IsWrite
        Selector    = $Selector
        DataSet     = $DataSet
        BodySetName = if ($DataSet -and $BodyParameterSetMap.ContainsKey($FunctionName)) { $BodyParameterSetMap[$FunctionName].SetName } else { 'Parameters' }
        RequireField= $DataSet -and $BodyParameterSetMap.ContainsKey($FunctionName) -and [bool]$BodyParameterSetMap[$FunctionName].RequireField
        Members     =@($Members | ForEach-Object { [PSCustomObject]@{ Endpoint = $_; Model = $_.Model; SetName = $_.SetName; Switch = $_.Switch; Selector = $_.Selector; IsDefault = $_.IsDefault } })
        Aliases     = @($FunctionAliasMap[$FunctionName] | Where-Object { $_ })
    })

}

$Units = @(Get-OrdinalSortedItem -Items @($Units) -Key { "$($_.Category)|$($_.Function)" })

#EndRegion  [ Combine Endpoints ]

#Region     [ Generate Functions ]

Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating [ $($Units.Count) ] functions"

if ($PSCmdlet.ShouldProcess($PublicPath, 'Prepare the public function folder')) {
    if (-not (Test-Path -Path $PublicPath)) { New-Item -Path $PublicPath -ItemType Directory > $null }
}

$GeneratedFiles = [System.Collections.Generic.List[string]]::new()

foreach ($Unit in $Units) {

    $FunctionName   = $Unit.Function
    $Members        = $Unit.Members
    $Selector       = $Unit.Selector
    $IsSelector     = [bool]$Selector
    $Merged         = ($Members.Count -gt 1) -and -not $IsSelector
    $AllModels      = @($Members.Model)
    $DefaultMember  = $Members[0]

    $AllNames       = @($AllModels.OrderedParameters.Name)
    $PagedMembers   = @($Members | Where-Object { $_.Model.HasPaging })
    $AnyPaging      = $PagedMembers.Count -gt 0
    $AnyHeader      = [bool]($AllModels | Where-Object { $_.HeaderParameters.Count })
    $AnyBody        = [bool]($AllModels | Where-Object { $_.BodyParameters.Count })

    $SelectorValues = @()
    if ($IsSelector) {
        $SelectorValues = @($Members.Selector)
        if ($Selector.All) { $SelectorValues = @('All') + $SelectorValues }
    }

    # The members whose parameters are declared, a selector function declares the parameters of one endpoint
    $DeclaredMembers = if ($IsSelector) { @($DefaultMember) } else { @($Members) }

    #Region     [ Help ]

    $Help = [System.Collections.Generic.List[string]]::new()
    $Help.Add('<#')
    $Help.Add('    .SYNOPSIS')
    $Help.Add((Format-HelpBlock -Text (($Members | ForEach-Object { if ($_.Endpoint.Summary) { $_.Endpoint.Summary.TrimEnd('.') } else { "Calls the $($_.Endpoint.Method) method of the $($_.Endpoint.Path) endpoint" } } | Select-Object -Unique) -join ' / ')))
    $Help.Add('')
    $Help.Add('    .DESCRIPTION')

    foreach ($Member in $Members) {

        $Endpoint       = $Member.Endpoint
        $Summary        = if ($Endpoint.Summary) { $Endpoint.Summary } else { "Calls the $($Endpoint.Path) endpoint" }
        $Description    = ConvertTo-HelpText -Text $Endpoint.Operation.description

        $SetPrefix = if ($IsSelector) { "-$($Selector.Parameter) $($Member.Selector) - " }
                     elseif ($Merged -and $Member.Switch) { "Parameter set [ $($Member.SetName) ] (-$($Member.Switch)) - " }
                     elseif ($Merged) { "Parameter set [ $($Member.SetName) ] - " }
                     else { '' }
        $Help.Add((Format-HelpBlock -Text "${SetPrefix}The $FunctionName cmdlet invokes the $($Endpoint.Method) method of the $($Endpoint.Path) endpoint ($($Summary.TrimEnd('.')))"))
        $Help.Add('')
        if ($Description) {
            $Help.Add((Format-HelpBlock -Text $Description))
            $Help.Add('')
        }

        if ($Endpoint.Operation.deprecated -eq $true -or $Endpoint.Operation.summary -match 'DEPRECATED') {
            $Help.Add('        This endpoint is deprecated by Datto and may be removed in a future API version')
            $Help.Add('')
        }

    }

    if ($DescriptionMap.ContainsKey($FunctionName)) {
        $Help.Add((Format-HelpBlock -Text $DescriptionMap[$FunctionName]))
        $Help.Add('')
    }

    if ($Unit.IsWrite) {
        $Help.Add('        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it')
    }
    else { $Help.RemoveAt($Help.Count - 1) }

    $Documented = @{}
    foreach ($Member in $DeclaredMembers) {
        foreach ($Parameter in $Member.Model.OrderedParameters) {

            if ($Documented.ContainsKey($Parameter.Name)) { continue }
            $Documented[$Parameter.Name] = $true

            $Help.Add('')
            $Help.Add("    .PARAMETER $($Parameter.Name)")
            $ParameterText = $Parameter.Description
            if ($Parameter.In -eq 'data' -and $Unit.DataSet) { $ParameterText = "Defines the whole request body. Accepts a hashtable, an object, or a JSON string`n`nUsed instead of the other body parameters" }
            $Help.Add((Format-HelpBlock -Text $ParameterText))

            if ($Parameter.Enum.Count -gt 0 -and $Parameter.Enum.Count -le 25) {
                $Help.Add('')
                $Help.Add('        Allowed values:')
                $Help.Add("        $(($Parameter.Enum | ForEach-Object { "'$_'" }) -join ', ')")
            }
            elseif ($Parameter.Enum.Count -gt 25) {
                $Help.Add('')
                $Help.Add("        Allowed values: $($Parameter.Enum.Count) values are accepted, use tab completion to view them")
            }

            if ($Parameter.PsType -like '*[[]]' -and $Parameter.In -ne 'body') {
                $Help.Add('')
                $Help.Add('        Accepts multiple values which are sent to the API as a comma separated list')
            }

        }
    }

    if ($Unit.DataSet) {
        $Help.Add('')
        $Help.Add('    .PARAMETER Data')
        $Help.Add('        Defines the whole request body. Accepts a hashtable, an object, or a JSON string')
        $Help.Add('')
        $Help.Add('        Used instead of the other body parameters')
    }

    if ($IsSelector) {
        $Help.Add('')
        $Help.Add("    .PARAMETER $($Selector.Parameter)")
        $Help.Add("        $($Selector.Help)")
        $Help.Add('')
        foreach ($Member in $Members) { $Help.Add("        $($Member.Selector) = $($Member.Endpoint.Method) $($Member.Endpoint.Path)") }
        if ($Selector.All) { $Help.Add('        All = every endpoint above, the results are returned one after the other') }
        $Help.Add('')
        $Help.Add("        Default value: $($Selector.Default)")
    }

    foreach ($Member in ($Members | Where-Object { $_.Switch -and -not $IsSelector })) {
        $Help.Add('')
        $Help.Add("    .PARAMETER $($Member.Switch)")
        $Help.Add("        Uses the $($Member.Endpoint.Method) $($Member.Endpoint.Path) endpoint ($($Member.Endpoint.Summary.TrimEnd('.')))")
        if ($Member.IsDefault) {
            $Help.Add('')
            $Help.Add('        This is the default, the switch is optional')
        }
    }

    if ($AnyPaging) {
        $Help.Add('')
        $Help.Add('    .PARAMETER AllResults')
        $Help.Add('        Returns all items from the endpoint by requesting every page of the results')
    }

    $Help.Add('')
    $Help.Add('    .PARAMETER Raw')
    $Help.Add('        Returns the full API response (pageDetails & data) instead of only the data')

    foreach ($Member in $Members) {

        $Endpoint   = $Member.Endpoint
        $Model      = $Member.Model

        $MandatorySplat = ($Model.OrderedParameters | Where-Object Mandatory | ForEach-Object {
            if ($_.In -eq 'data') { "-Data $(if ($ExampleDataMap.ContainsKey($FunctionName)) { $ExampleDataMap[$FunctionName] } else { '@{}' })" }
            elseif ($_.PsType -like '*[[]]' -and -not $_.Enum) { "-$($_.Name) $(Get-SampleValue -Parameter $_), $(Get-SampleValue -Parameter $_)" }
            else { "-$($_.Name) $(Get-SampleValue -Parameter $_)" }
        }) -join ' '

        $SelectText = if ($IsSelector -and $Member.Selector -ne $Selector.Default) { "-$($Selector.Parameter) $($Member.Selector)" }
                      elseif ($Member.Switch -and -not $Member.IsDefault) { "-$($Member.Switch)" }
                      else { '' }

        $FieldText   = if ($Unit.RequireField) { $BodyParameterSetMap[$FunctionName].Example } else { '' }
        $BaseCommand = (@($FunctionName, $MandatorySplat, $SelectText, $FieldText) | Where-Object { $_ }) -join ' '

        $Help.Add('')
        $Help.Add('    .EXAMPLE')
        $Help.Add("        $BaseCommand$(if ($Endpoint.IsWrite) { ' -WhatIf' })")
        $Help.Add('')

        if ($Endpoint.IsWrite)      { $Help.Add("        Shows the $($Endpoint.Method) request to the $($Endpoint.Path) endpoint without sending it") }
        else                        { $Help.Add("        Returns the result of the $($Endpoint.Path) endpoint") }

        if ($Unit.DataSet) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $DataSample = if ($ExampleDataMap.ContainsKey($FunctionName)) { $ExampleDataMap[$FunctionName] } else { '$Body' }
            $Help.Add("        $(@($FunctionName, (($Model.PathParameters | ForEach-Object { "-$($_.Name) $(Get-SampleValue -Parameter $_)" }) -join ' ')) -join ' ' -replace '\s+$', '') -Data $DataSample -WhatIf")
            $Help.Add('')
            $Help.Add("        Shows the $($Endpoint.Method) request with the request body defined in $(if ($DataSample -eq '$Body') { '$Body' } else { 'the -Data parameter' }) without sending it")
        }

        if ($Model.HasPaging -and $Model.HasPage -and $Model.HasMax) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -Page 1 -Max 10")
            $Help.Add('')
            $Help.Add("        Returns the second page (pages start at 0) of 10 items from the $($Endpoint.Path) endpoint")
        }

        if ($Model.HasPaging) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -AllResults")
            $Help.Add('')
            $Help.Add("        Returns every item from the $($Endpoint.Path) endpoint by requesting every page of the results")
        }

    }

    if ($IsSelector -and $Selector.All) {
        $AllSplat = ($DefaultMember.Model.OrderedParameters | Where-Object Mandatory | ForEach-Object { "-$($_.Name) $(Get-SampleValue -Parameter $_)" }) -join ' '
        $Help.Add('')
        $Help.Add('    .EXAMPLE')
        $Help.Add("        $((@($FunctionName, $AllSplat) | Where-Object { $_ }) -join ' ') -$($Selector.Parameter) All")
        $Help.Add('')
        $Help.Add('        Returns the results of every endpoint of the function, one after the other')
    }

    $Help.Add('')
    $Help.Add('    .NOTES')

    foreach ($Member in $Members) {
        $Help.Add("        Endpoint : $($Member.Endpoint.Method) $($Member.Endpoint.Path)")
    }

    $Help.Add('')
    $Help.Add('    .LINK')
    $Help.Add("        $GithubPageUri/site/$($Unit.Category)/$FunctionName.html")
    $Help.Add('#>')

    #EndRegion  [ Help ]

    #Region     [ Code ]

    $DefaultSetName = if ($Merged) { $DefaultMember.SetName } elseif ($Unit.DataSet) { $Unit.BodySetName } else { $null }

    $Binding = @()
    if ($DefaultSetName) { $Binding += "DefaultParameterSetName = '$DefaultSetName'" }
    if ($Unit.IsWrite) { $Binding += 'SupportsShouldProcess = $true'; $Binding += "ConfirmImpact = 'High'" }

    $Code = [System.Collections.Generic.List[string]]::new()
    $Code.Add("function $FunctionName {")
    foreach ($Line in $Help) { $Code.Add($Line) }
    $Code.Add('')
    $Code.Add("    [CmdletBinding($($Binding -join ', '))]")
    if ($Unit.Aliases.Count) { $Code.Add("    [Alias($(($Unit.Aliases | ForEach-Object { "'$_'" }) -join ', '))]") }
    $Code.Add('    param (')

    $ParamLines = [System.Collections.Generic.List[string]]::new()

    # A parameter that is in more than one parameter set is only declared once
    $Declared = [ordered]@{}
    foreach ($Member in $DeclaredMembers) {
        $Position = 0
        foreach ($Parameter in $Member.Model.OrderedParameters) {
            $Key = $Parameter.Name.ToLowerInvariant()
            if (-not $Declared.Contains($Key)) { $Declared[$Key] = [System.Collections.Generic.List[object]]::new() }
            $Declared[$Key].Add([PSCustomObject]@{ Member = $Member; Parameter = $Parameter; Position = $(if ($Parameter.In -eq 'path') { $Position++; $Position - 1 }) })
        }
    }

    # Path parameters are listed first
    # The keys are sorted, sorting the values would unroll the entry lists of parameters that are in more than one parameter set
    $OrderedKeys = @($Declared.Keys | Sort-Object -Stable -Property { if ($Declared[$_] | Where-Object { $_.Parameter.In -eq 'path' }) { 0 } else { 1 } })

    foreach ($Key in $OrderedKeys) {

        $Entries = $Declared[$Key]
        $First  = $Entries[0].Parameter
        $Lines  = [System.Collections.Generic.List[string]]::new()

        if (($Entries.Parameter.PsType | Select-Object -Unique).Count -gt 1) {
            throw "The parameter [ $($First.Name) ] of [ $FunctionName ] uses different types in its parameter sets"
        }

        foreach ($Entry in $Entries) {

            # A flat body function has the 'Parameters' (or $BodyParameterSetMap) & 'Data' parameter sets, body parameters are only in the first set
            $SetNames = if ($Merged) { @($Entry.Member.SetName) }
                        elseif ($Unit.DataSet -and $Entry.Parameter.In -eq 'body') { @($Unit.BodySetName) }
                        elseif ($Unit.DataSet) { @($Unit.BodySetName, 'Data') }
                        else { @('') }

            foreach ($SetName in $SetNames) {

                $SetText = if ($SetName) { ", ParameterSetName = '$SetName'" } else { '' }

                if ($Entry.Parameter.In -eq 'path') {
                    $Lines.Add("        [Parameter(Mandatory = `$true, Position = $($Entry.Position), ValueFromPipelineByPropertyName = `$true$SetText)]")
                }
                elseif ($Entry.Parameter.In -eq 'data') {
                    $Lines.Add("        [Parameter(Mandatory = `$true, ValueFromPipeline = `$true$SetText)]")
                }
                else {
                    $Lines.Add("        [Parameter(Mandatory = `$$($Entry.Parameter.Mandatory.ToString().ToLower())$SetText)]")
                }

            }

        }

        $ParameterAliases = [System.Collections.Generic.List[string]]::new()

        $PathEntry = $Entries | Where-Object { $_.Parameter.In -eq 'path' } | Select-Object -First 1
        if ($PathEntry -and $PathEntry.Member.Model.PathParameters.Count -eq 1) {
            # Lets the items returned by another function be piped in by their uid or id property
            $PathParameter = $PathEntry.Parameter
            if ($PathParameter.ApiName -match '(?i).uid$' -and -not ($AllNames | Where-Object { $_ -ieq 'uid' })) { $ParameterAliases.Add("'Uid'") }
            elseif ($PathParameter.ApiName -match '(?i)[^u]id$' -and -not ($AllNames | Where-Object { $_ -ieq 'id' })) { $ParameterAliases.Add("'Id'") }
        }
        if ($First.ApiName -and $First.Name -ine $First.ApiName) { $ParameterAliases.Add("'$($First.ApiName)'") }
        foreach ($Alias in @($ParameterAliasMap["$FunctionName|$($First.Name)"] | Where-Object { $_ })) { $ParameterAliases.Add("'$Alias'") }
        if ($ParameterAliases.Count) { $Lines.Add("        [Alias($($ParameterAliases -join ', '))]") }

        if ($PathEntry) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }
        elseif ($Entries | Where-Object { $_.Parameter.Mandatory -and $_.Parameter.PsType -in '[string]', '[string[]]' }) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }

        if ($First.Enum.Count -gt 0) { $Lines.Add("        [ValidateSet($(($First.Enum | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ', '))]") }
        if ($First.Range) { $Lines.Add("        [ValidateRange($($First.Range[0]), $($First.Range[1]))]") }
        if ($First.ApiName -in 'page', 'max' -and $First.PsType -eq '[int64]') { $Lines.Add("        [ValidateRange($(if ($First.ApiName -eq 'page') { 0 } else { 1 }), [int64]::MaxValue)]") }

        $Lines.Add("        $($First.PsType)`$$($First.Name)")
        $ParamLines.Add(($Lines -join "`n"))

    }

    if ($Unit.DataSet) {
        $ParamLines.Add("        [Parameter(Mandatory = `$true, ValueFromPipeline = `$true, ParameterSetName = 'Data')]`n        [object]`$Data")
    }

    if ($IsSelector) {
        $ParamLines.Add("        [Parameter(Mandatory = `$false)]`n        [ValidateSet($(($SelectorValues | ForEach-Object { "'$_'" }) -join ', '))]`n        [string]`$$($Selector.Parameter) = '$($Selector.Default)'")
    }

    foreach ($Member in ($Members | Where-Object { $_.Switch -and -not $IsSelector })) {
        $ParamLines.Add("        [Parameter(Mandatory = `$$((-not $Member.IsDefault).ToString().ToLower()), ParameterSetName = '$($Member.SetName)')]`n        [switch]`$$($Member.Switch)")
    }

    if ($AnyPaging) {
        $Lines = foreach ($PagedMember in ($PagedMembers | Where-Object { $_ -in $DeclaredMembers })) {
            $SetText = if ($Merged) { ", ParameterSetName = '$($PagedMember.SetName)'" } else { '' }
            "        [Parameter(Mandatory = `$false$SetText)]"
        }
        $ParamLines.Add((@($Lines) + '        [switch]$AllResults') -join "`n")
    }

    $ParamLines.Add("        [Parameter(Mandatory = `$false)]`n        [switch]`$Raw")

    $Code.Add(($ParamLines -join ",`n`n"))
    $Code.Add('    )')
    $Code.Add('')
    $Code.Add('    begin {')
    $Code.Add('')
    $Code.Add('        $FunctionName   = $MyInvocation.InvocationName')
    $Code.Add('        $ParameterName  = $FunctionName + ''_Parameters'' -replace ''-'',''_''')
    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    process {')
    $Code.Add('')
    $Code.Add('        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"')
    $Code.Add('')

    if ($AnyHeader) { $Code.Add('        $RequestHeaders = @{}') }
    if ($AnyBody)   { $Code.Add('        $HasData = $false'); $Code.Add('        $RequestData = @{}') }
    if ($AnyHeader -or $AnyBody) { $Code.Add('') }

    $SwitchNames = @($Members | Where-Object { $_.Switch -and -not $IsSelector } | ForEach-Object { $_.Switch })

    if ($IsSelector) {

        # Every endpoint of a selector function has the same parameters, only the path is different
        $Code.Add("        `$ResourceUris = switch (`$$($Selector.Parameter)) {")
        if ($Selector.All) {
            $AllPaths = ($Members | ForEach-Object { "`"$((Get-MemberCode -Member $_ -Pad '')[0] -replace '^\$ResourceUri = "', '' -replace '"$', '')`"" }) -join ', '
            $Code.Add("            'All' { $AllPaths }")
        }
        foreach ($Member in $Members) {
            $UriLine = (Get-MemberCode -Member $Member -Pad '')[0] -replace '^\$ResourceUri = ', ''
            $Code.Add("            '$($Member.Selector)' { $UriLine }")
        }
        $Code.Add('        }')
        foreach ($Line in (Get-MemberCode -Member $DefaultMember -Pad '        ' -ExtraExclude @($Selector.Parameter) | Select-Object -Skip 1)) { $Code.Add($Line) }

    }
    elseif ($Merged) {

        $Code.Add('        switch ($PSCmdlet.ParameterSetName) {')
        foreach ($Member in $Members) {
            $Code.Add("            '$($Member.SetName)' {")
            foreach ($Line in (Get-MemberCode -Member $Member -Pad '                ' -ExtraExclude $SwitchNames)) { $Code.Add($Line) }
            $Code.Add('            }')
        }
        $Code.Add('        }')

    }
    else {
        foreach ($Line in (Get-MemberCode -Member $Members[0] -Pad '        ' -DataSet $Unit.DataSet -RequireField $Unit.RequireField)) { $Code.Add($Line) }
    }

    $InvokePad = if ($IsSelector) { '            ' } else { '        ' }

    $Code.Add('')
    if ($IsSelector) {
        $Code.Add('        foreach ($ResourceUri in $ResourceUris) {')
        $Code.Add('')
    }
    $Code.Add("$InvokePad`$InvokeParams = @{")
    $Code.Add("$InvokePad    Method      = '$($Unit.Method)'")
    $Code.Add("$InvokePad    ResourceURI = `$ResourceUri")
    $Code.Add("$InvokePad    UriFilter   = `$UriParameters")
    if ($AnyPaging) { $Code.Add("$InvokePad    AllResults  = `$AllResults") }
    $Code.Add("$InvokePad    Raw         = `$Raw")
    $Code.Add("$InvokePad}")
    if ($AnyHeader) { $Code.Add("${InvokePad}if (`$RequestHeaders.Count) { `$InvokeParams.Headers = `$RequestHeaders }") }
    if ($AnyBody)   { $Code.Add("${InvokePad}if (`$HasData) { `$InvokeParams.Data = `$RequestData }") }

    $Code.Add('')
    $Code.Add("${InvokePad}Set-Variable -Name `$ParameterName -Value `$InvokeParams -Scope Global -Force -Confirm:`$false -WhatIf:`$false")
    $Code.Add('')

    if ($Unit.IsWrite) {
        $Code.Add("${InvokePad}if (`$PSCmdlet.ShouldProcess(`$ResourceUri, `"`$FunctionName ($($Unit.Method))`")) {")
        $Code.Add("$InvokePad    Invoke-$($Prefix)Request @InvokeParams")
        $Code.Add("$InvokePad}")
    }
    else {
        $Code.Add("${InvokePad}Invoke-$($Prefix)Request @InvokeParams")
    }

    if ($IsSelector) {
        $Code.Add('')
        $Code.Add('        }')
    }

    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    end {}')
    $Code.Add('')
    $Code.Add('}')

    #EndRegion  [ Code ]

    $FolderPath = Join-Path -Path $PublicPath -ChildPath $Unit.Category
    $FilePath   = Join-Path -Path $FolderPath -ChildPath "$FunctionName.ps1"

    if ($PSCmdlet.ShouldProcess($FilePath, 'Create public function')) {
        if (-not (Test-Path -Path $FolderPath)) { New-Item -Path $FolderPath -ItemType Directory > $null }
        [System.IO.File]::WriteAllText($FilePath, (($Code -join "`n") + "`n"), $Utf8NoBom)
    }

    $GeneratedFiles.Add($FilePath)

}

# Nothing is deleted. Files that are no longer generated (such as functions of an older spec) are moved to the archive folder
# because ModuleBuilder would add every file in the Public folder to the built module
$GeneratedSet = [System.Collections.Generic.HashSet[string]]::new([string[]]@($GeneratedFiles), [System.StringComparer]::OrdinalIgnoreCase)
$StaleFiles   = @(Get-ChildItem -Path $PublicPath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { -not $GeneratedSet.Contains($_.FullName) })

foreach ($StaleFile in $StaleFiles) {

    $ArchiveFile = Join-Path -Path $ArchivePath -ChildPath $StaleFile.FullName.Substring($ModulePath.Length + 1)

    if ($PSCmdlet.ShouldProcess($StaleFile.FullName, "Move to [ $ArchiveFile ]")) {
        New-Item -Path (Split-Path -Path $ArchiveFile -Parent) -ItemType Directory -Force > $null
        Move-Item -Path $StaleFile.FullName -Destination $ArchiveFile -Force
    }

}

# Folders that are empty after the stale files were moved are removed
if ($StaleFiles.Count -and -not $WhatIfPreference) {
    Get-ChildItem -Path $PublicPath -Directory -Recurse | Sort-Object -Property { $_.FullName.Length } -Descending | Where-Object { -not (Get-ChildItem -Path $_.FullName -Force) } | Remove-Item -Force
}

if ($StaleFiles.Count) { Write-Verbose " -       - Moved [ $($StaleFiles.Count) ] files that are no longer generated to [ $ArchivePath ]" }

#EndRegion  [ Generate Functions ]

#Region     [ Manifest & CSV ]

Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Updating module manifest & endpoints.csv"

$ModuleFileEntries = @(
    foreach ($File in $PrivateFiles) { 'Private/' + (($File.FullName.Substring($ModulePath.Length + 1)) -replace '^Private[\\/]', '' -replace '\\', '/') }
    foreach ($File in (Get-OrdinalSortedItem -Items @($GeneratedFiles) -Key { $_ -replace '\\', '/' })) { 'Public/' + (($File.Substring($PublicPath.Length + 1)) -replace '\\', '/') }
)

$NestedModules      = ($ModuleFileEntries | ForEach-Object { "                    '$_'" }) -join ",`n"
$ExportedFunctions  = (@(Get-OrdinalSortedItem -Items @((@($PrivateFunctions.Name) + @($Units.Function) | Select-Object -Unique))) | ForEach-Object { "        '$_'" }) -join ",`n"

$PrivateAliases = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) {
        foreach ($Attribute in $Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' }) {
            foreach ($Argument in $Attribute.PositionalArguments) { $Argument.Value }
        }
    }
}

$AllAliases         = @(@($PrivateAliases) + @($Units.Aliases) | Where-Object { $_ } | Select-Object -Unique)
$ExportedAliases    = if ($AllAliases.Count) { "@(`n" + ((@(Get-OrdinalSortedItem -Items $AllAliases) | ForEach-Object { "        '$_'" }) -join ",`n") + "`n    )" } else { '@()' }

if ($PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {

    $Manifest = [System.IO.File]::ReadAllText($ManifestPath)

    $Manifest = [regex]::Replace($Manifest, '(?s)    NestedModules = .*?(?=\r?\n\r?\n    # Functions to export)', "    NestedModules = @(`n$NestedModules`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    FunctionsToExport = .*?(?=\r?\n\r?\n    # Cmdlets to export)', "    FunctionsToExport = @(`n$ExportedFunctions`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    AliasesToExport = .*?(?=\r?\n\r?\n    # List of all modules)', "    AliasesToExport = $ExportedAliases")

    [System.IO.File]::WriteAllText($ManifestPath, $Manifest, $Utf8NoBom)

}

# endpoints.csv
$CsvRows = [System.Collections.Generic.List[object]]::new()

foreach ($Function in (Get-OrdinalSortedItem -Items @($PrivateFunctions) -Key { $_.File.FullName -replace '\\', '/' })) {

    $Method = switch -Regex ($Function.Name) {
        '^(Get|Test|Invoke|ConvertTo|Import)-'          { 'GET' }
        '^Request-'                                     { 'POST' }
        '^Remove-'                                      { 'DELETE' }
        default                                         { 'PUT' }
    }

    $CsvRows.Add([PSCustomObject]@{ Category = 'Internal'; EndpointUri = ''; Method = $Method; Function = $Function.Name; Example = 'N/A'; Complete = 'Yes'; Notes = '' })

}

$UnitLookup = @{}
foreach ($Unit in $Units) { foreach ($Member in $Unit.Members) { $UnitLookup["$($Member.Endpoint.Method) $($Member.Endpoint.Path)"] = [PSCustomObject]@{ Unit = $Unit; Member = $Member } } }

foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($Endpoints) -Key { "$($_.Path)`t$(@('GET','POST','PUT','PATCH','DELETE').IndexOf($_.Method))" })) {

    $Lookup = $UnitLookup["$($Endpoint.Method) $($Endpoint.Path)"]
    $Notes  = [System.Collections.Generic.List[string]]::new()

    if ($Lookup.Unit.Selector) { $Notes.Add("Selector $($Lookup.Unit.Selector.Parameter)=$($Lookup.Member.Selector)") }
    elseif ($Lookup.Member.SetName) { $Notes.Add("Parameter set $($Lookup.Member.SetName)") }
    if ($Lookup.Member.Switch -and -not $Lookup.Unit.Selector) { $Notes.Add("Switch $($Lookup.Member.Switch)$(if ($Lookup.Member.IsDefault) { ' (default)' })") }
    if ($Endpoint.Model.HasPaging) { $Notes.Add('Paged') }
    if ($Endpoint.Operation.deprecated -eq $true) { $Notes.Add('Deprecated') }
    if ($Endpoint.IsWrite) { $Notes.Add('Write') }

    $Example = if ($ExampleMap.ContainsKey($Endpoint.Function)) { $ExampleMap[$Endpoint.Function] } else { '' }

    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = $Endpoint.Function; Example = $Example; Complete = 'Yes'; Notes = ($Notes -join '; ') })

}

# HEAD endpoints only check if an item exists & are tracked without a function
foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($HeadEndpoints) -Key { $_.Path })) {
    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = ''; Example = ''; Complete = 'No'; Notes = 'Not generated' })
}

if ($PSCmdlet.ShouldProcess($CsvPath, 'Update endpoints.csv')) {
    # Written with LF line endings on every platform so that the generated file is identical on Windows, Linux, & macOS
    $CsvText = (@($CsvRows | ConvertTo-Csv -NoTypeInformation -UseQuotes AsNeeded) -join "`n") + "`n"
    [System.IO.File]::WriteAllText($CsvPath, $CsvText, $Utf8NoBom)
}

#EndRegion  [ Manifest & CSV ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

$MergedCount    = @($Units | Where-Object { $_.Members.Count -gt 1 }).Count
$WriteCount     = @($Units | Where-Object IsWrite).Count

Write-Output "Generated [ $($Units.Count) ] functions ([ $WriteCount ] write, [ $MergedCount ] combined) across [ $(($Units.Category | Select-Object -Unique).Count) ] categories, tracked [ $($Endpoints.Count) ] endpoints"
