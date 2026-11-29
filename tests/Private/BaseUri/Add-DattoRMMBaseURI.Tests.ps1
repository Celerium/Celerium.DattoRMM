<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-DattoRMMBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-DattoRMMBaseURI, Get-DattoRMMBaseURI, & Remove-DattoRMMBaseURI functions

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
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing the base uri functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-DattoRMMBaseURI -WarningAction SilentlyContinue
    }

    Context "[ Add-DattoRMMBaseURI ] testing function" {

        It "Should have an alias of [ Set-DattoRMMBaseURI ]" {
            Get-Alias -Name Set-DattoRMMBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Uses the API uri of the <_> platform" -ForEach 'Pinotage', 'Merlot', 'Concord', 'Vidal', 'Zinfandel', 'Syrah' {
            Add-DattoRMMBaseURI -DataCenter $_
            Get-DattoRMMBaseURI | Should -BeExactly "https://$($_.ToLowerInvariant())-api.centrastage.net"
            Get-DattoRMMBaseURI -AndApiUri | Should -BeExactly "https://$($_.ToLowerInvariant())-api.centrastage.net/api"
        }

        It "Keeps the 1.x -Platform parameter name as an alias" {
            Add-DattoRMMBaseURI -Platform Merlot
            Get-DattoRMMBaseURI | Should -Be 'https://merlot-api.centrastage.net'
        }

        It "Converts the web portal url to the API url" {
            Add-DattoRMMBaseURI -BaseURI 'https://zinfandel.rmm.datto.com/'
            Get-DattoRMMBaseURI | Should -Be 'https://zinfandel-api.centrastage.net'
        }

        It "Removes the API version of the 1.x API path (/api/v2)" {
            Add-DattoRMMBaseURI -BaseURI 'https://zinfandel-api.centrastage.net' -BaseApiUri '/api/v2'
            Get-DattoRMMBaseURI -AndApiUri | Should -Be 'https://zinfandel-api.centrastage.net/api'
        }

        It "Removes a cached access token" {
            Set-Variable -Name DattoRMMModuleAccessToken -Value ([PSCustomObject]@{ access_token = 'old' }) -Scope Global -Force
            Add-DattoRMMBaseURI -DataCenter Zinfandel
            Get-Variable -Name DattoRMMModuleAccessToken -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Sets the base uri" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
        }

        It "Should accept a value from the pipeline" {
            'https://api.example.org' | Add-DattoRMMBaseURI
            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
        }

        It "Removes a trailing slash" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org/'
            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
        }

        It "Only keeps the scheme & host" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org/api/v2/account?max=1'
            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
        }

        It "Rejects an invalid uri <_>" -ForEach 'http://api.example.org', 'api.example.org', 'ftp://api.example.org', 'not a uri' {
            { Add-DattoRMMBaseURI -BaseURI $_ } | Should -Throw '*not valid*'
            Get-DattoRMMBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-DattoRMMBaseURI ] testing function" {

        It "Warns when the base uri is not set" {
            Get-DattoRMMBaseURI -WarningVariable uriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the complete api uri with -AndApiUri" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Get-DattoRMMBaseURI -AndApiUri | Should -Be 'https://api.example.org/api'
        }

    }

    Context "[ Remove-DattoRMMBaseURI ] testing function" {

        It "Removes the base uri" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Remove-DattoRMMBaseURI
            Get-DattoRMMBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-DattoRMMBaseURI -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Remove-DattoRMMBaseURI -WhatIf
            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
        }

    }

}
