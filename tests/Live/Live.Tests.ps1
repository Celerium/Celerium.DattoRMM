<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real Datto RMM API

.DESCRIPTION
    Pester tests that make real GET requests against the Datto RMM API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    all of the following environment variables are set:

        DATTORMM_BASE_URI           The API or web portal url of the platform, such as https://zinfandel-api.centrastage.net
        DATTORMM_API_KEY            A Datto RMM API key
        DATTORMM_API_SECRET_KEY     A Datto RMM API secret key

    Every request is a read-only GET request (plus the token request), no write function is ever called
    & no job is ever run. Datto RMM has strict rate limits, so the tests only make a small number of
    requests with small page sizes. Tests that need data (a site, a device, etc.) are skipped when the
    account does not have any

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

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
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]($env:DATTORMM_BASE_URI -and $env:DATTORMM_API_KEY -and $env:DATTORMM_API_SECRET_KEY)
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if ($env:DATTORMM_BASE_URI -and $env:DATTORMM_API_KEY -and $env:DATTORMM_API_SECRET_KEY) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment

        # Data used by the tests that need an existing item, $null when the account does not have any
        $SitePage       = Get-DattoRMMAccountSite -Max 1 -Raw
        $FirstSite      = @($SitePage.sites) | Select-Object -First 1
        $FirstDevice    = if ($FirstSite) { Get-DattoRMMSiteDevice -SiteUid $FirstSite.uid -Max 1 | Select-Object -First 1 }

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Authentication" {

        It "Test-DattoRMMAPIKey returns a 200 status code" {
            (Test-DattoRMMAPIKey).StatusCode | Should -Be 200
        }

        It "Caches the access token" {
            $Token = Get-DattoRMMAccessToken
            $Token.ExpiresOn | Should -BeGreaterThan ([datetime]::UtcNow)
        }

        It "Rejects invalid API keys" {
            { Request-DattoRMMAccessToken -ApiKey 'invalid' -ApiSecretKey 'invalid' } | Should -Throw '*Unable to request an access token*'
        }

    }

    Context "Account & system" {

        It "Get-DattoRMMAccount returns the account" {
            (Get-DattoRMMAccount).uid | Should -Not -BeNullOrEmpty
        }

        It "Get-DattoRMMSystem returns the status, request rate, & pagination" {
            (Get-DattoRMMSystem).status | Should -Not -BeNullOrEmpty
            (Get-DattoRMMSystem -RequestRate).accountUid | Should -Not -BeNullOrEmpty
            (Get-DattoRMMSystem -Pagination).max | Should -BeGreaterThan 0
        }

        It "Get-DattoRMMAccountSite -Raw returns the page details & the first page is page 0" {
            $SitePage.PSObject.Properties.Name | Should -Contain 'pageDetails'
            @($SitePage.sites).Count | Should -BeLessOrEqual 1
            if ($SitePage.pageDetails.nextPageUrl) { $SitePage.pageDetails.nextPageUrl | Should -Match 'page=1' }
        }

        It "-AllResults follows the next page url (sites, or the default device filters on large accounts)" {
            # Only a few pages are requested to respect the rate limits
            $Total = [int]$SitePage.pageDetails.totalCount
            $Name  = 'sites'
            if ($Total -lt 2 -or $Total -gt 250) {
                # The filter pages do not always report a totalCount, so the filters of one large page are counted
                $Name  = 'default filters'
                $Total = @(Get-DattoRMMFilter -Max 250).Count
            }
            if ($Total -lt 2 -or $Total -gt 250) { Set-ItResult -Skipped -Because "a paging test needs between 2 & 250 items, the account has [ $Total ] $Name"; return }

            $Max = [int][Math]::Ceiling($Total / 3)
            $All = if ($Name -eq 'sites') { @(Get-DattoRMMAccountSite -Max $Max -AllResults) } else { @(Get-DattoRMMFilter -Max $Max -AllResults) }
            $All.Count | Should -Be $Total
            @($All.id | Select-Object -Unique).Count | Should -Be $Total
        }

    }

    Context "Sites, devices, alerts, & filters" {

        It "Get-DattoRMMSite gets a single site" {
            if (-not $FirstSite) { Set-ItResult -Skipped -Because 'the account does not have a site'; return }
            (Get-DattoRMMSite -SiteUid $FirstSite.uid).uid | Should -Be $FirstSite.uid
        }

        It "Get-DattoRMMDevice gets a single device" {
            if (-not $FirstDevice) { Set-ItResult -Skipped -Because 'the site does not have a device'; return }
            (Get-DattoRMMDevice -DeviceUid $FirstDevice.uid).uid | Should -Be $FirstDevice.uid
        }

        It "Get-DattoRMMAccountAlert returns the open alerts" {
            { Get-DattoRMMAccountAlert -Max 1 } | Should -Not -Throw
        }

        It "Get-DattoRMMFilter returns the default filters" {
            { Get-DattoRMMFilter -Max 1 } | Should -Not -Throw
        }

        It "Get-DattoRMMActivityLog returns the activity logs" {
            { Get-DattoRMMActivityLog -Size 1 } | Should -Not -Throw
        }

    }

}
