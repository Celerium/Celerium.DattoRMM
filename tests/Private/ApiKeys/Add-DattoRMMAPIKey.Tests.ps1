<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-DattoRMMAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-DattoRMMAPIKey, Get-DattoRMMAPIKey, & Remove-DattoRMMAPIKey functions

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

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-DattoRMMAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-DattoRMMAPIKey ] testing function" {

        It "Should have an alias of [ Set-DattoRMMAPIKey ]" {
            Get-Alias -Name Set-DattoRMMAPIKey | Should -Not -BeNullOrEmpty
        }

        It "Stores the API key as plain text & the secret key as a SecureString" {
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            $Key = Get-DattoRMMAPIKey
            $Key.ApiKey | Should -BeExactly 'public123'
            $Key.ApiSecretKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Should accept the secret key from the pipeline" {
            'secret123' | Add-DattoRMMAPIKey -ApiKey 'public123'
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'secret123'
        }

        It "Should accept the keys by position" {
            Add-DattoRMMAPIKey 'public123' 'secret123'
            $Key = Get-DattoRMMAPIKey -AsPlainText
            $Key.ApiKey | Should -Be 'public123'
            $Key.ApiSecretKey | Should -Be 'secret123'
        }

        It "Should accept a SecureString secret key" {
            $Secure = ConvertTo-SecureString 'secure123' -AsPlainText -Force
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKeySecureString $Secure
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'secure123'
        }

        It "Prompts for the secret key when none is provided" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted' -AsPlainText -Force }
            Add-DattoRMMAPIKey -ApiKey 'public123'
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'prompted'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requires the API key" {
            (Get-Command -Name Add-DattoRMMAPIKey).Parameters['ApiKey'].Attributes.Mandatory | Should -Contain $true
        }

        It "Keeps the 1.x -ApiKeySecureString parameter name as an alias" {
            $Secure = ConvertTo-SecureString 'secure123' -AsPlainText -Force
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiKeySecureString $Secure
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'secure123'
        }

        It "Removes a cached access token" {
            Set-Variable -Name DattoRMMModuleAccessToken -Value ([PSCustomObject]@{ access_token = 'old' }) -Scope Global -Force
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            Get-Variable -Name DattoRMMModuleAccessToken -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Replaces existing keys" {
            Add-DattoRMMAPIKey -ApiKey 'public1' -ApiSecretKey 'first'
            Add-DattoRMMAPIKey -ApiKey 'public2' -ApiSecretKey 'second'
            $Key = Get-DattoRMMAPIKey -AsPlainText
            $Key.ApiKey | Should -Be 'public2'
            $Key.ApiSecretKey | Should -Be 'second'
        }

    }

    Context "[ Get-DattoRMMAPIKey ] testing function" {

        It "Warns when no keys are set" {
            Get-DattoRMMAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the secret key as a SecureString by default" {
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            (Get-DattoRMMAPIKey).ApiSecretKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Returns plain text with -AsPlainText" {
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            $Key = Get-DattoRMMAPIKey -AsPlainText
            $Key.ApiKey | Should -BeExactly 'public123'
            $Key.ApiSecretKey | Should -BeExactly 'secret123'
        }

    }

    Context "[ Remove-DattoRMMAPIKey ] testing function" {

        It "Removes both keys" {
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            Remove-DattoRMMAPIKey
            Get-DattoRMMAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name DattoRMMModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name DattoRMMModuleApiSecretKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-DattoRMMAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'secret123'
            Remove-DattoRMMAPIKey -WhatIf
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'secret123'
        }

    }

}
