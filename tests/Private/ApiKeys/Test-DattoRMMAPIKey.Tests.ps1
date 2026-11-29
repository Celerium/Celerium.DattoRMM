<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Test-DattoRMMAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Test-DattoRMMAPIKey, Request-DattoRMMAccessToken, & Get-DattoRMMAccessToken functions

.DESCRIPTION
    Pester tests for the Test-DattoRMMAPIKey, Request-DattoRMMAccessToken, & Get-DattoRMMAccessToken functions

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
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-Variable -Name DattoRMMModuleAccessToken -Scope Global -Force -ErrorAction SilentlyContinue
    }

    Context "[ $CommandName ] testing function" {

        It "Writes an error when the base uri or API keys are not set" {
            Remove-DattoRMMAPIKey -WarningAction SilentlyContinue
            Remove-DattoRMMBaseURI -WarningAction SilentlyContinue
            Test-DattoRMMAPIKey -ErrorVariable testError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
        }

        It "Requests a token & makes a single GET request to the /v2/account endpoint with the bearer token" {
            Add-DattoRMMBaseURI -BaseUri 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public' -ApiSecretKey 'secret'

            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ access_token = 'token123'; token_type = 'bearer'; expires_in = 3600 } }
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            $Result = Test-DattoRMMAPIKey
            $Result.StatusCode | Should -Be 200
            $Result.URI | Should -Be 'https://api.example.org/api/v2/account'

            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri -eq 'https://api.example.org/api/v2/account' -and $Headers['Authorization'] -eq 'Bearer token123'
            }
        }

        It "Returns the status code when the token request fails" {
            Add-DattoRMMBaseURI -BaseUri 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public' -ApiSecretKey 'secret'

            Mock Invoke-RestMethod -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Unauthorized')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw $Ex
            }
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected request' }

            $Result = Test-DattoRMMAPIKey
            $Result.StatusCode | Should -Be 401
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Allows a custom base uri" {
            Add-DattoRMMBaseURI -BaseUri 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public' -ApiSecretKey 'secret'

            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ access_token = 'token123'; expires_in = 3600 } }
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            (Test-DattoRMMAPIKey -BaseUri 'https://custom.example.org/').URI | Should -Be 'https://custom.example.org/api/v2/account'
            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://custom.example.org/auth/oauth/token' }
        }

    }

    Context "[ Request-DattoRMMAccessToken ] testing function" {

        BeforeEach {
            Add-DattoRMMBaseURI -BaseUri 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public key' -ApiSecretKey 'se+cr&et'
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ access_token = 'token123'; token_type = 'bearer'; expires_in = 3600; scope = 'default' } }
        }

        It "Should have an alias of [ Set-DattoRMMAccessToken ]" {
            Get-Alias -Name Set-DattoRMMAccessToken | Should -Not -BeNullOrEmpty
        }

        It "Exchanges the url encoded API keys for a token with the public client" {
            $Token = Request-DattoRMMAccessToken
            $Token.access_token | Should -Be 'token123'

            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $Uri -eq 'https://api.example.org/auth/oauth/token' -and
                $ContentType -eq 'application/x-www-form-urlencoded' -and
                $Body -eq 'grant_type=password&username=public%20key&password=se%2Bcr%26et' -and
                $Headers['Authorization'] -eq ('Basic ' + [Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes('public-client:public')))
            }
        }

        It "Caches the token with the time it expires" {
            Request-DattoRMMAccessToken > $null
            $Cached = Get-DattoRMMAccessToken
            $Cached.access_token | Should -Be 'token123'
            $Cached.ExpiresOn | Should -BeGreaterThan ([datetime]::UtcNow.AddMinutes(50))
            $Cached.BaseUri | Should -Be 'https://api.example.org'
        }

        It "Returns the cached token until it expires" {
            Request-DattoRMMAccessToken > $null
            Request-DattoRMMAccessToken > $null
            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests a new token with -Force" {
            Request-DattoRMMAccessToken > $null
            Request-DattoRMMAccessToken -Force > $null
            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Requests a new token when the cached token is about to expire" {
            Set-Variable -Name DattoRMMModuleAccessToken -Scope Global -Force -Value ([PSCustomObject]@{ access_token = 'old'; ExpiresOn = [datetime]::UtcNow.AddMinutes(1); BaseUri = 'https://api.example.org' })
            (Request-DattoRMMAccessToken).access_token | Should -Be 'token123'
            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests a new token when the cached token is for another base uri" {
            Set-Variable -Name DattoRMMModuleAccessToken -Scope Global -Force -Value ([PSCustomObject]@{ access_token = 'old'; ExpiresOn = [datetime]::UtcNow.AddHours(1); BaseUri = 'https://other.example.org' })
            (Request-DattoRMMAccessToken).access_token | Should -Be 'token123'
        }

        It "Throws a clear error when the token request fails" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'Bad credentials' }
            { Request-DattoRMMAccessToken } | Should -Throw '*Unable to request an access token*'
        }

        It "Throws when the API keys are not set" {
            Remove-DattoRMMAPIKey
            { Request-DattoRMMAccessToken } | Should -Throw '*Add-DattoRMMAPIKey*'
        }

    }

    Context "[ Get-DattoRMMAccessToken ] testing function" {

        It "Warns when there is no cached token" {
            Get-DattoRMMAccessToken -WarningVariable TokenWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $TokenWarning | Should -Not -BeNullOrEmpty
        }

    }

}
