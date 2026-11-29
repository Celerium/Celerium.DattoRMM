<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-DattoRMMRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-DattoRMMRequest function

.DESCRIPTION
    Pester tests for the Invoke-DattoRMMRequest function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    Add-FakeHttpException

    Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
    Add-DattoRMMAPIKey -ApiKey 'public' -ApiSecretKey 'secret'

    $ExpectedAuthorization = 'Bearer token-1'

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/json; charset=utf-8')
        $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Content)
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new($Bytes)
        }
    }

    function New-PagedResponse {
        # Creates a paged response such as the /v2/account/sites endpoint returns
        param ([int]$Page, [int]$TotalPages, [string]$DataName = 'sites', [string]$NextHost = 'https://api.example.org')
        $Next = if ($Page -lt $TotalPages - 1) { "$NextHost/api/v2/account/sites?max=2&page=$($Page + 1)" } else { $null }
        $Body = [ordered]@{
            pageDetails = [ordered]@{ count = 2; totalCount = $TotalPages * 2; prevPageUrl = $null; nextPageUrl = $Next }
            $DataName   = @( @{ id = "$Page-a" }, @{ id = "$Page-b" } )
        }
        New-FakeResponse -Content ($Body | ConvertTo-Json -Depth 5 -Compress)
    }

    function ConvertFrom-Body {
        param ($Body)
        if ($Body -is [byte[]]) { return [System.Text.Encoding]::UTF8.GetString($Body) }
        return "$Body"
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Every request uses a fake token, the token request is tested in Test-DattoRMMAPIKey.Tests.ps1
    $Script:TokenCount = 0
    Mock Request-DattoRMMAccessToken -ModuleName $ModuleName { $Script:TokenCount++; [PSCustomObject]@{ access_token = "token-$Script:TokenCount" } }

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
    Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    BeforeEach {
        $Script:TokenCount = 0
    }

    Context "[ $CommandName ] write requests" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"id":1}' }
        }

        It "Exposes every method" {
            $Attribute = (Get-Command Invoke-DattoRMMRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET', 'POST', 'PUT', 'PATCH', 'DELETE')
        }

        It "Sends the [ <_> ] method with the UTF-8 JSON body & query string" -ForEach 'POST', 'PUT', 'PATCH', 'DELETE' {
            Invoke-DattoRMMRequest -Method $_ -ResourceURI '/v2/site/abc/variable' -UriFilter @{ max = 5 } -Data @{ a = 1 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $_ -and "$Uri" -eq 'https://api.example.org/api/v2/site/abc/variable?max=5' -and (ConvertFrom-Body $Body) -eq '{"a":1}' -and $ContentType -like 'application/json*'
            }
        }

        It "Sends a write request without a body" {
            Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/device/abc/site/def' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $null -eq $Body -and $ContentType -like 'application/json*' }
        }

        It "Sends a JSON string body as is" {
            Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/site' -Data '{"x":[1,2]}' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (ConvertFrom-Body $Body) -eq '{"x":[1,2]}' }
        }

        It "Sends non ASCII characters as UTF-8" {
            Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/site' -Data @{ name = ('Caf' + [char]0x00E9) } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body -is [byte[]] -and (ConvertFrom-Body $Body) -eq ('{"name":"Caf' + [char]0x00E9 + '"}') }
        }

        It "Never retries a write request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/site' -WarningAction SilentlyContinue } | Should -Throw '*503*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Never resends a write request that was rejected with a 401 status code" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unauthorized')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoRMMRequest -Method POST -ResourceURI '/v2/site/abc' -WarningAction SilentlyContinue } | Should -Throw '*401*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Ignores -AllResults for a write request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 0 -TotalPages 3 }
            Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/site' -AllResults > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"uid":"ABC"}' }
        }

        AfterEach {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public' -ApiSecretKey 'secret'
        }

        It "Throws when the base uri or API keys are not set" {
            Remove-DattoRMMAPIKey
            { Invoke-DattoRMMRequest -ResourceURI '/v2/account' } | Should -Throw '*Add-DattoRMMAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with the bearer token, the user agent, & the query string" {
            Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -UriFilter @{ page = 2; max = 10 } > $null

            Should -Invoke Request-DattoRMMAccessToken -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq 'https://api.example.org/api/v2/account/sites?max=10&page=2' -and
                $Headers['Authorization'] -eq $ExpectedAuthorization -and $Headers['Accept'] -eq 'application/json' -and $UserAgent -match '^Celerium.DattoRMM/' -and $null -eq $Body
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-DattoRMMRequest -ResourceURI 'v2/account' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/api/v2/account' }
        }

        It "Sends additional headers but never overwrites the Authorization header" {
            Invoke-DattoRMMRequest -ResourceURI '/v2/account' -Headers @{ 'X-Test' = '1'; 'Authorization' = 'other' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['X-Test'] -eq '1' -and $Headers['Authorization'] -eq $ExpectedAuthorization
            }
        }

        It "Does not store the access token in the debug variable" {
            Invoke-DattoRMMRequest -ResourceURI '/v2/account' > $null
            $DebugValue = Get-Variable -Name 'Invoke_DattoRMMRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Headers['Authorization'] | Should -Be 'Bearer *******'
            ($DebugValue.Headers.Values -join ' ') | Should -Not -Match 'token-1'
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns the data of a paged response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 0 -TotalPages 3 }
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites'
            @($Result).Count | Should -Be 2
            $Result[0].id | Should -Be '0-a'
        }

        It "Returns the activities of the activity log response, not the error property" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"pageDetails":{"count":1},"error":null,"activities":[{"id":"1"}]}' }
            @(Invoke-DattoRMMRequest -ResourceURI '/v2/activity-logs').id | Should -Be @('1')
        }

        It "Returns the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 0 -TotalPages 3 }
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -Raw
            $Result.pageDetails.totalCount | Should -Be 6
            @($Result.sites).Count | Should -Be 2
        }

        It "Returns an object response as is" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"uid":"ABC","name":"Site"}' }
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/site/ABC'
            $Result.uid | Should -Be 'ABC'
            $Result.name | Should -Be 'Site'
        }

        It "Returns the items of an array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"uid":1},{"uid":2}]' }
            @(Invoke-DattoRMMRequest -ResourceURI '/v2/device/macAddress/001122334455').uid | Should -Be @(1, 2)
        }

        It "Returns an array response with one item" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"uid":1}]' }
            $Result = @(Invoke-DattoRMMRequest -ResourceURI '/v2/device/macAddress/001122334455')
            $Result.Count | Should -Be 1
            $Result[0].uid | Should -Be 1
        }

        It "Returns nothing for an empty array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[]' }
            Invoke-DattoRMMRequest -ResourceURI '/v2/device/macAddress/001122334455' | Should -BeNullOrEmpty
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            $Result = Invoke-DattoRMMRequest -Method POST -ResourceURI '/v2/alert/abc/resolve'
            $Result | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It "Returns text responses as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            Invoke-DattoRMMRequest -ResourceURI '/v2/example' | Should -Be 'OK'
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"name":"Caf' + [char]0x00E9 + '"}') -ContentType 'application/json' }
            (Invoke-DattoRMMRequest -ResourceURI '/v2/site/ABC').name | Should -Be ('Caf' + [char]0x00E9)
        }

        It "Reads an object with property names that only differ by case on PowerShell 7+" -Skip:($PSVersionTable.PSVersion.Major -lt 7) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"alertContext":{"OID":"1","oid":"2"}}' }
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/alert/abc'
            $Result['alertContext']['OID'] | Should -Be '1'
        }

    }

    Context "[ $CommandName ] paging" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Page = if ("$Uri" -match 'page=(\d+)') { [int]$Matches[1] } else { 0 }
                New-PagedResponse -Page $Page -TotalPages 3
            }
        }

        It "Returns only the first page by default" {
            @(Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites').Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Follows the nextPageUrl with -AllResults" {
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -UriFilter @{ max = 2 } -AllResults

            @($Result).Count | Should -Be 6
            $Result.id | Should -Be @('0-a', '0-b', '1-a', '1-b', '2-a', '2-b')
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/api/v2/account/sites?max=2' }
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/api/v2/account/sites?max=2&page=2' }
        }

        It "Returns every item & the page details with -AllResults -Raw" {
            $Result = Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -AllResults -Raw
            @($Result.sites).Count | Should -Be 6
            $Result.pageDetails.count | Should -Be 6
            $Result.pageDetails.totalCount | Should -Be 6
            $Result.pageDetails.nextPageUrl | Should -BeNullOrEmpty
        }

        It "Never sends the access token to another host" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 0 -TotalPages 3 -NextHost 'https://evil.example.org' }
            { Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -AllResults } | Should -Throw '*not the Datto RMM API host*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when the response does not have page details" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"id":1},{"id":2}]' }
            @(Invoke-DattoRMMRequest -ResourceURI '/v2/device/macAddress/001122334455' -AllResults).Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when there are no items" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"pageDetails":{"count":0,"totalCount":0,"nextPageUrl":null},"sites":[]}' }
            Invoke-DattoRMMRequest -ResourceURI '/v2/account/sites' -AllResults | Should -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*not found*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoRMMRequest -ResourceURI '/v2/account' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests a new token once when a GET request is rejected with a 401 status code" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unauthorized')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoRMMRequest -ResourceURI '/v2/account' -WarningAction SilentlyContinue } | Should -Throw '*401*Unauthorized*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Request-DattoRMMAccessToken -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Force -eq $true }
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Headers['Authorization'] -eq 'Bearer token-2' }
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('unavailable')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                    throw $Ex
                }
                New-FakeResponse -Content '{"uid":"ABC"}'
            }

            (Invoke-DattoRMMRequest -ResourceURI '/v2/site/ABC' -WarningAction SilentlyContinue).uid | Should -Be 'ABC'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-DattoRMMRequest -ResourceURI '/v2/account' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('rate limited')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = 429; Headers = @{ 'Retry-After' = '7' } }
                    throw $Ex
                }
                New-FakeResponse -Content '{"uid":"ABC"}'
            }

            Invoke-DattoRMMRequest -ResourceURI '/v2/site/ABC' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Uses the API error detail in the exception message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Bad Request')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 400; Headers = @{} }
                $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'BadRequest', 'InvalidOperation', $null)
                $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"message":"The from value is not valid"}')
                throw $Record
            }
            { Invoke-DattoRMMRequest -ResourceURI '/v2/activity-logs' -WarningAction SilentlyContinue } | Should -Throw '*The from value is not valid*'
        }

    }

}
