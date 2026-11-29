<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for every generated public function

.DESCRIPTION
    Pester tests that verify every endpoint in the endpoints.csv file has a public function
    and that each function calls the expected endpoint with the expected method

    Invoke-DattoRMMRequest is mocked in every test, & Invoke-WebRequest\Invoke-RestMethod are mocked
    to throw, so no real API calls are ever made

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.DattoRMM',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName    = (Get-Item -Path $PSCommandPath).Name

    $EndpointData       = Get-TestEndpointData
    $Implemented        = $EndpointData.Implemented

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Mock Invoke-DattoRMMRequest -ModuleName $ModuleName { }
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
    Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

    $ModulePath         = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $EndpointData       = Get-TestEndpointData

    $Spec               = Get-TestSpec

    function Get-TestQueryName {
        # Returns the API names of the query parameters of an endpoint in the spec
        param ([string]$Path, [string]$Method)

        $Operation = $Spec['paths'][$Path][$Method.ToLowerInvariant()]
        if (-not (Test-TestKey -Dictionary $Operation -Key 'parameters')) { return }

        foreach ($Parameter in @($Operation['parameters'])) {
            if (Test-TestKey -Dictionary $Parameter -Key '$ref') {
                $Name = $Parameter['$ref'] -replace '^#/components/parameters/', ''
                $Parameter = $Spec['components']['parameters'][$Name]
            }
            if ($Parameter['in'] -eq 'query') { $Parameter['name'] }
        }
    }

    function Get-TestCallParameter {
        # The parameters that call one endpoint of a function
        param ($Row, [switch]$All)

        $Command    = Get-Command -Name $Row.functionName -Module $ModuleName
        $Exclude    = @($Row.selectorName | Where-Object { $_ })
        $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $Row.parameterSet -Exclude $Exclude -All:$All

        # Functions that need at least one body field (the field parameters are optional)
        $RequiredField = @{ 'Set-DattoRMMDeviceUDF' = @{ Udf1 = 'abc' } }
        if ($RequiredField.ContainsKey($Row.functionName)) { foreach ($Key in $RequiredField[$Row.functionName].Keys) { $Parameters[$Key] = $RequiredField[$Row.functionName][$Key] } }

        if ($Row.selectorName) { $Parameters[$Row.selectorName] = $Row.selectorValue }
        if ($Row.switchName) { $Parameters[$Row.switchName] = [switch]$true }
        if ($Row.isWrite) { $Parameters.Confirm = $false }

        return $Parameters
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Has a function for every endpoint" {
            $EndpointData.NotImplemented.Count | Should -Be 0
            $EndpointData.Implemented.Count | Should -BeGreaterOrEqual 60
        }

        It "Tracks the GET, PUT, POST, & DELETE methods" {
            foreach ($Method in 'GET', 'PUT', 'POST', 'DELETE') { $EndpointData.Implemented.httpMethod | Select-Object -Unique | Should -Contain $Method }
        }

        It "Combines endpoints into one function with parameter sets, switches, or selectors" {
            $Combined = $EndpointData.Implemented | Group-Object { $_.functionName } | Where-Object { $_.Count -gt 1 }
            foreach ($Name in 'Get-DattoRMMDevice', 'Get-DattoRMMAuditDevice', 'Get-DattoRMMJob', 'Get-DattoRMMJobResult', 'Get-DattoRMMSiteDevice', 'Get-DattoRMMSystem', 'Set-DattoRMMAlert', 'Get-DattoRMMAccountAlert', 'Get-DattoRMMDeviceAlert', 'Get-DattoRMMSiteAlert', 'Get-DattoRMMFilter') {
                $Combined.Name | Should -Contain $Name
            }
        }

        It "Keeps every 1.x function name" {
            $Names = @(
                'Get-DattoRMMAccount', 'Get-DattoRMMAccountAlert', 'Get-DattoRMMAccountComponent', 'Get-DattoRMMAccountDevice', 'Get-DattoRMMAccountDnetSiteMapping',
                'Get-DattoRMMAccountSite', 'Get-DattoRMMAccountUser', 'Get-DattoRMMAccountVariable', 'New-DattoRMMAccountVariable', 'Remove-DattoRMMAccountVariable',
                'Set-DattoRMMAccountVariable', 'Get-DattoRMMActivityLog', 'Get-DattoRMMAlert', 'Set-DattoRMMAlert', 'Get-DattoRMMAuditDevice', 'Get-DattoRMMAuditESXI',
                'Get-DattoRMMAuditPrint', 'Get-DattoRMMDevice', 'Get-DattoRMMDeviceAlert', 'Get-DattoRMMDevicePatch', 'Move-DattoRMMDevice', 'New-DattoRMMDeviceJob',
                'Set-DattoRMMDeviceUDF', 'Set-DattoRMMDeviceWarranty', 'Get-DattoRMMFilter', 'Get-DattoRMMJob', 'Get-DattoRMMJobResult', 'Get-DattoRMMSite',
                'Get-DattoRMMSiteAlert', 'Get-DattoRMMSiteDevice', 'Get-DattoRMMSiteFilter', 'Get-DattoRMMSitePatch', 'Get-DattoRMMSiteSetting', 'Get-DattoRMMSiteVariable',
                'New-DattoRMMSite', 'New-DattoRMMSiteVariable', 'Remove-DattoRMMSiteProxy', 'Remove-DattoRMMSiteVariable', 'Set-DattoRMMSite', 'Set-DattoRMMSiteProxy',
                'Set-DattoRMMSiteVariable', 'Get-DattoRMMSystem', 'Reset-DattoRMMUserApiKey'
            )
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Name in $Names) { $Exported | Should -Contain $Name }
        }

        It "Exports a function for every tracked function" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in ($EndpointData.Implemented.functionName | Select-Object -Unique)) { $Exported | Should -Contain $Function }
        }

        It "Tracks every other exported function as Internal" {
            $Tracked = $EndpointData.Implemented.functionName
            $Other = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -notin $Tracked }
            foreach ($Function in $Other) { $EndpointData.Internal.Function | Should -Contain $Function }
        }

        It "Marks every endpoint that is not a GET endpoint as a write endpoint" {
            $Bad = $EndpointData.Implemented | Where-Object { $_.isWrite -ne ($_.httpMethod -ne 'GET') }
            $Bad | Should -BeNullOrEmpty
        }

        It "Uses Get- for GET endpoints & an approved verb other than Get- for write endpoints" {
            $Approved = (Get-Verb).Verb
            $Bad = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function -and -not (
                ($_.Method -eq 'GET' -and $_.Function -like 'Get-*') -or
                ($_.Method -ne 'GET' -and $_.Function -notlike 'Get-*' -and ($_.Function -split '-')[0] -in $Approved)
            ) }
            $Bad | Should -BeNullOrEmpty
        }

        It "Tracks every endpoint of the spec" {
            if (-not $Spec) { Set-ItResult -Skipped -Because 'the spec was not found in the docs folder'; return }

            $Expected = foreach ($Path in @($Spec['paths'].Keys)) { foreach ($Method in @($Spec['paths'][$Path].Keys)) { if ($Method -in 'get', 'post', 'put', 'patch', 'delete', 'head') { "$($Method.ToUpper()) $Path" } } }
            $Tracked  = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" }
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

    }

    Context "[ <functionName> ] <httpMethod> <endpointUri>" -ForEach $Implemented {

        It "[ <functionName> ] is exported by the module" {
            Get-Command -Name $FunctionName -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "[ <functionName> ] calls the endpoint with the expected request" {
            $Parameters = Get-TestCallParameter -Row $_

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -match $PathPattern -and $ResourceURI -notmatch '[{}]'
            }
        }

        It "[ <functionName> ] sends every query parameter of the endpoint & nothing else" {
            $Parameters = Get-TestCallParameter -Row $_ -All

            $ExpectedNames = (@(Get-TestQueryName -Path $EndpointUri -Method $HttpMethod) | Sort-Object) -join ','

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (@($UriFilter.Keys) | Sort-Object) -join ',' -eq $ExpectedNames }
        }

        It "[ <functionName> ] has a -Raw parameter" {
            (Get-Command -Name $FunctionName -Module $ModuleName).Parameters.Keys | Should -Contain 'Raw'
        }

        It "[ <functionName> ] has an -AllResults parameter when the endpoint is paged" {
            $Parameters = (Get-Command -Name $FunctionName -Module $ModuleName).Parameters
            if ($IsPaged) { $Parameters.Keys | Should -Contain 'AllResults' }
            elseif ($Parameters.ContainsKey('AllResults')) { $Parameters['AllResults'].ParameterSets.Keys | Should -Not -Contain $ParameterSet }
        }

        It "[ <functionName> ] does not send anything with -WhatIf" -Skip:(-not $IsWrite) {
            $Parameters = Get-TestCallParameter -Row $_
            $Parameters.Remove('Confirm')

            & $FunctionName @Parameters -WhatIf > $null

            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $ModuleName ] behavior" {

        It "Passes -AllResults & -Raw to the request" {
            Get-DattoRMMAccountSite -AllResults -Raw > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $AllResults -eq $true -and $Raw -eq $true -and $ResourceURI -eq '/v2/account/sites' }
        }

        It "Sends -Page & -Max as page & max" {
            Get-DattoRMMAccountSite -Page 2 -Max 10 -SiteName 'Main' > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter['page'] -eq 2 -and $UriFilter['max'] -eq 10 -and $UriFilter['siteName'] -eq 'Main' -and $UriFilter.Count -eq 3
            }
        }

        It "Only has -AllResults on functions that return pages" {
            (Get-Command -Name Get-DattoRMMAccountDevice).Parameters.Keys | Should -Contain 'AllResults'
            (Get-Command -Name Get-DattoRMMAccount).Parameters.Keys | Should -Not -Contain 'AllResults'
            (Get-Command -Name Get-DattoRMMSite).Parameters.Keys | Should -Not -Contain 'AllResults'
        }

        It "Sends a switch query parameter as a boolean" {
            Get-DattoRMMAccountAlert -Muted > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['muted'] -is [bool] -and $UriFilter['muted'] -eq $true }
        }

        It "Gets the open alerts by default & the resolved alerts with -AlertType Resolved" {
            Get-DattoRMMSiteAlert -SiteUid 'abc' > $null
            Get-DattoRMMSiteAlert -SiteUid 'abc' -AlertType Resolved > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/site/abc/alerts/open' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/site/abc/alerts/resolved' }
        }

        It "Requests every endpoint of a selector function with -AlertType All" {
            Get-DattoRMMAccountAlert -AlertType All -Max 5 > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 2 -Exactly -ParameterFilter { $UriFilter['max'] -eq 5 -and -not $UriFilter.ContainsKey('alertType') }
        }

        It "Gets the default filters by default & the custom filters with -FilterType Custom" {
            Get-DattoRMMFilter > $null
            Get-DattoRMMFilter -FilterType Custom > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/filter/default-filters' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/filter/custom-filters' }
        }

        It "Selects the endpoint with a switch" {
            Get-DattoRMMSystem > $null
            Get-DattoRMMSystem -RequestRate > $null
            Get-DattoRMMSystem -Pagination > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/system/status' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/system/request_rate' -and $UriFilter.Count -eq 0 }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/system/pagination' }
        }

        It "Gets a device by uid, id, or MAC address" {
            Get-DattoRMMDevice -DeviceUid 'abc' > $null
            Get-DattoRMMDevice -DeviceId 5 > $null
            Get-DattoRMMDevice -MacAddress '001122334455' > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/device/abc' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/device/id/5' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/device/macAddress/001122334455' }
        }

        It "Keeps the 1.x -STDOUT, -STDERR, -Component, -Software, & -NetworkInterface switches" {
            Get-DattoRMMJobResult -JobUID 'job' -DeviceUID 'dev' -STDOUT > $null
            Get-DattoRMMJobResult -JobUID 'job' -DeviceUID 'dev' -STDERR > $null
            Get-DattoRMMJob -JobUID 'job' -Component > $null
            Get-DattoRMMAuditDevice -DeviceUID 'dev' -Software > $null
            Get-DattoRMMSiteDevice -SiteUID 'site' -NetworkInterface > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/job/job/results/dev/stdout' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/job/job/results/dev/stderr' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/job/job/components' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/audit/device/dev/software' }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/site/site/devices/network-interface' }
        }

        It "Formats the activity log dates as UTC" {
            $From = [datetime]::new(2026, 1, 2, 3, 4, 5, [System.DateTimeKind]::Utc)
            Get-DattoRMMActivityLog -From $From -Entities 'device' -Size 5 > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['from'] -is [datetime] -and ($UriFilter['entities'] -join ',') -eq 'device' -and $UriFilter['size'] -eq 5 }
        }

        It "Escapes path parameters" {
            Get-DattoRMMSite -SiteUid 'a/b c' > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/site/a%2Fb%20c' }
        }

        It "Accepts the path parameter from the pipeline by the uid property" {
            [PSCustomObject]@{ uid = 'abc'; name = 'Main' } | Get-DattoRMMSiteVariable > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/site/abc/variables' }
        }

        It "Does not allow the parameters of different endpoints to be mixed" {
            { Get-DattoRMMDevice -DeviceUid 'abc' -MacAddress '001122334455' } | Should -Throw
        }

        It "Sends the variable as a JSON body with a boolean masked property" {
            New-DattoRMMAccountVariable -Name 'Example' -Value '1' -Masked -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/v2/account/variable' -and $Data['name'] -eq 'Example' -and $Data['value'] -eq '1' -and $Data['masked'] -is [bool] -and $Data['masked'] -eq $true -and $UriFilter.Count -eq 0
            }
        }

        It "Sends the whole request body with -Data (1.x usage)" {
            $Body = @{ name = 'Site'; description = 'Example' }
            New-DattoRMMSite -Data $Body -Confirm:$false > $null
            $Body | New-DattoRMMSite -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 2 -Exactly -ParameterFilter { $Method -eq 'PUT' -and $ResourceURI -eq '/v2/site' -and $Data['name'] -eq 'Site' }
        }

        It "Keeps the 1.x -Note parameter name of the site functions as an alias" {
            Set-DattoRMMSite -SiteUid 'abc' -Name 'Site' -Note 'Example' -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'POST' -and $Data['notes'] -eq 'Example' }
        }

        It "Creates a site with parameters & a hashtable proxy setting" {
            New-DattoRMMSite -Name 'Site' -Note 'Example' -OnDemand -ProxySettings @{ type = 'http'; host = 'proxy' } -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/v2/site' -and $Data['name'] -eq 'Site' -and $Data['notes'] -eq 'Example' -and $Data['onDemand'] -eq $true -and $Data['proxySettings']['host'] -eq 'proxy'
            }
        }

        It "Creates a quick job with parameters" {
            New-DattoRMMDeviceJob -DeviceUid 'abc' -JobName 'Job' -JobComponent @{ componentUid = 'c1'; variables = @() } -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/v2/device/abc/quickjob' -and $Data['jobName'] -eq 'Job' -and $Data['jobComponent']['componentUid'] -eq 'c1'
            }
        }

        It "Keeps the 1.x -ProxyHost parameter name" {
            Set-DattoRMMSiteProxy -SiteUid 'abc' -Type 'http' -ProxyHost 'proxy' -Port 8080 -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Data['host'] -eq 'proxy' -and $Data['port'] -eq 8080 -and $Data['type'] -eq 'http' }
        }

        It "Validates the allowed values of a body property" {
            { Set-DattoRMMSiteProxy -SiteUid 'abc' -Type 'NotValid' -Confirm:$false } | Should -Throw
        }

        It "Has a parameter for every user defined field of the spec in the 'Fields' parameter set" {
            $Command    = Get-Command -Name Set-DattoRMMDeviceUDF -Module $ModuleName
            $Expected   = @($Spec['components']['schemas']['Udf']['properties'].Keys)
            $Expected.Count | Should -Be 300
            foreach ($Name in $Expected) {
                $Command.Parameters.ContainsKey($Name) | Should -BeTrue
                $Command.Parameters[$Name].ParameterSets.Keys | Should -Be @('Fields')
            }
            $Command.DefaultParameterSet | Should -Be 'Fields'
            $Command.Parameters['Data'].ParameterSets.Keys | Should -Be @('Data')
        }

        It "Sends only the user defined fields that are defined (1.x lowercase names work)" {
            Set-DattoRMMDeviceUDF -DeviceUid 'abc' -udf1 'Example' -Udf300 '' -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/v2/device/abc/udf' -and $Data.Count -eq 2 -and $Data['udf1'] -eq 'Example' -and $Data.ContainsKey('udf300') -and $Data['udf300'] -eq '' -and $UriFilter.Count -eq 0
            }
        }

        It "Sends the user defined fields with -Data unchanged" {
            $Script:UdfBody = @{ udf1 = 'Example'; udf5 = '' }
            Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Data $Script:UdfBody -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'POST' -and [object]::ReferenceEquals($Data, $Script:UdfBody) }
        }

        It "Accepts the user defined fields from the pipeline (1.x usage)" {
            @{ udf2 = 'Piped' } | Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Data['udf2'] -eq 'Piped' }
        }

        It "Throws a clear error when no user defined field is defined" {
            { Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Confirm:$false } | Should -Throw '*at least one field parameter*'
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not allow -Data & a field parameter to be mixed" {
            { Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Udf1 'a' -Data @{ udf2 = 'b' } -Confirm:$false } | Should -Throw
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not send the user defined fields with -WhatIf (either parameter set)" {
            Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Udf1 'Example' -WhatIf > $null
            Set-DattoRMMDeviceUDF -DeviceUid 'abc' -Data @{ udf1 = 'Example' } -WhatIf > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Resolves an alert by default & mutes an alert with -Mute" {
            Set-DattoRMMAlert -AlertUid 'abc' -Confirm:$false > $null
            Set-DattoRMMAlert -AlertUid 'abc' -Mute -Confirm:$false > $null
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/alert/abc/resolve' -and $UriFilter.Count -eq 0 }
            Should -Invoke Invoke-DattoRMMRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/v2/alert/abc/mute' -and $UriFilter.Count -eq 0 }
        }

    }

    Context "[ $ModuleName ] write function wiring" {

        BeforeAll {
            $WriteNames     = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
            $ReadNames      = @($EndpointData.Implemented | Where-Object { -not $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
        }

        It "Every write function asks for confirmation (SupportsShouldProcess & ConfirmImpact High)" {
            $WriteNames.Count | Should -BeGreaterThan 0
            $Bad = foreach ($Name in $WriteNames) {
                $Binding = (Get-Command -Name $Name -Module $ModuleName).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
                if (-not $Binding.SupportsShouldProcess -or $Binding.ConfirmImpact -ne 'High') { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every write function uses ShouldProcess before it sends a request" {
            $Bad = foreach ($Name in $WriteNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                $Should = $Definition.IndexOf('$PSCmdlet.ShouldProcess(')
                $Send   = $Definition.IndexOf('Invoke-DattoRMMRequest @InvokeParams')
                if ($Should -lt 0 -or $Send -lt $Should) { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every read function only sends GET requests" {
            $Bad = foreach ($Name in $ReadNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                if ($Definition -notmatch "Method\s*=\s*'GET'" -or $Definition -match "ShouldProcess") { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every alias points to an exported function" {
            $Aliases = (Get-Module -Name $ModuleName).ExportedAliases
            foreach ($Name in $Aliases.Keys) { (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Aliases[$Name].ReferencedCommand.Name }
        }

    }

}

Describe "Testing that nothing in the repository sends a write request automatically with [ $PesterTestName ]" -Tag @('public', 'writeSafety') {

    BeforeAll {

        $WriteFunctions = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)

        $RootPath   = Get-TestRootPath
        # The examples\Legacy folder keeps the 1.x examples that write to Datto RMM, they are clearly marked & never run automatically
        $ExamplesPath   = Join-Path -Path $RootPath -ChildPath 'examples'
        $LegacyPath     = Join-Path -Path $ExamplesPath -ChildPath 'Legacy'
        $AllExamples    = @(Get-ChildItem -Path $ExamplesPath -Filter '*.ps1' -File -Recurse)
        $Legacy         = @($AllExamples | Where-Object { $_.FullName.StartsWith($LegacyPath, [System.StringComparison]::OrdinalIgnoreCase) })
        $Examples       = @($AllExamples | Where-Object { $_ -notin $Legacy })
        $Scripts        = $Examples + @(Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'tests') -ChildPath 'Live') -Filter '*.ps1' -File)

        $ModuleFiles = @(Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1' -Recurse)

    }

    It "The example scripts & the live tests do not call a write function" {
        $Scripts.Count | Should -BeGreaterThan 2
        $Calls = foreach ($Script in $Scripts) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($Script.FullName, [ref]$null, [ref]$null)
            $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ -in $WriteFunctions } | ForEach-Object { "$($Script.Name): $_" }
        }
        $Calls | Should -BeNullOrEmpty
    }

    It "Every legacy example that writes to Datto RMM is clearly marked" {
        foreach ($Script in $Legacy) {
            (Get-Content -Path $Script.FullName -TotalCount 5) -join "`n" | Should -Match 'LEGACY 1\.x EXAMPLE - THIS SCRIPT WRITES TO DATTO RMM'
        }
    }

    It "Only the request, token, & test functions call the web cmdlets" {
        $Callers = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Calls = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -in 'Invoke-WebRequest', 'Invoke-RestMethod', 'Invoke-Expression', 'iex' }, $true)
            if ($Calls) { $File.Name }
        }

        if ($BuildTarget -eq 'built') { $Callers | Should -Be "$ModuleName.psm1" }
        else { $Callers | Sort-Object | Should -Be @('Invoke-DattoRMMRequest.ps1', 'Request-DattoRMMAccessToken.ps1', 'Test-DattoRMMAPIKey.ps1') }
    }

    It "The only function that sends a request that is not a GET request is Invoke-DattoRMMRequest (& the token request)" {
        $Hits = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Hashtables = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.HashtableAst] }, $true)
            foreach ($Hashtable in $Hashtables) {
                foreach ($Pair in $Hashtable.KeyValuePairs) {
                    if ($Pair.Item1.Extent.Text.Trim('"', "'") -eq 'Method') {
                        $Value = $Pair.Item2.Extent.Text.Trim().Trim('"', "'")
                        if ($Value -notin 'GET', 'POST', 'PUT', 'PATCH', 'DELETE', '$Method') { "$($File.Name)=$Value" }
                    }
                }
            }
        }
        $Hits | Should -BeNullOrEmpty
    }

}
