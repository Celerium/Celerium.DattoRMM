<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-DattoRMMModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Import, Get, & Remove DattoRMMModuleSettings functions

.DESCRIPTION
    Pester tests for the module settings functions

    The SecureString encryption cmdlets are mocked so that the tests behave the same on
    Windows, Linux, & macOS. A real DPAPI round trip is only tested on Windows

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

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.DattoRMM_Test_$([guid]::NewGuid().ToString('N'))"
}

AfterAll {
    if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Remove-DattoRMMAPIKey -WarningAction SilentlyContinue
        Remove-DattoRMMBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-token' -AsPlainText -Force
        }
    }

    Context "[ Export-DattoRMMModuleSettings ] testing function" {

        It "Throws when the required settings are not set" {
            { Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*not set*'
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Should export successfully" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue
            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & no plain text secret key" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'plain-text-token'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.DattoRMMModuleBaseUri                | Should -Be 'https://api.example.org'
            $ConfigFile.DattoRMMModuleBaseApiUri             | Should -Be '/api'
            $ConfigFile.DattoRMMModuleApiKey                 | Should -Be 'public123'
            $ConfigFile.DattoRMMModuleApiSecretKey           | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.DattoRMMModuleJSONConversionDepth    | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'plain-text-token'
        }

        It "Uses a custom configuration file name" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -DattoRMMConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "[ Get-DattoRMMModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath | Should -BeNullOrEmpty
        }

        It "Returns the stored configuration" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath).DattoRMMModuleBaseUri | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Import-DattoRMMModuleSettings ] testing function" {

        It "Sets the user agent & JSON depth when there is no configuration file" {
            Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath
            $DattoRMMModuleUserAgent | Should -Match '^Celerium.DattoRMM/'
            $DattoRMMModuleJSONConversionDepth | Should -Be 100
        }

        It "Imports the stored configuration" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-DattoRMMAPIKey
            Remove-DattoRMMBaseURI
            Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath

            Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
            (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'restored-token'
            (Get-DattoRMMAPIKey -AsPlainText).ApiKey | Should -Be 'public123'
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value 'this is not a data file'
            Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningVariable importWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
        }

        It "Uses the environment variables" {
            $SavedBase   = $env:DATTORMM_BASE_URI
            $SavedPublic = $env:DATTORMM_API_KEY
            $SavedSecret = $env:DATTORMM_API_SECRET_KEY
            try {
                $env:DATTORMM_BASE_URI         = 'https://env.example.org/'
                $env:DATTORMM_API_KEY   = 'env-public'
                $env:DATTORMM_API_SECRET_KEY   = 'env-secret'
                Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath

                Get-DattoRMMBaseURI | Should -Be 'https://env.example.org'
                (Get-DattoRMMAPIKey -AsPlainText).ApiKey | Should -Be 'env-public'
                (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'env-secret'
            }
            finally {
                $env:DATTORMM_BASE_URI         = $SavedBase
                $env:DATTORMM_API_KEY   = $SavedPublic
                $env:DATTORMM_API_SECRET_KEY   = $SavedSecret
            }
        }

        It "Warns & does not load the keys when only one key environment variable is set" {
            $SavedPublic = $env:DATTORMM_API_KEY
            $SavedSecret = $env:DATTORMM_API_SECRET_KEY
            try {
                $env:DATTORMM_API_KEY   = 'env-public'
                $env:DATTORMM_API_SECRET_KEY   = $null
                Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningVariable KeyWarning -WarningAction SilentlyContinue

                $KeyWarning | Should -Not -BeNullOrEmpty
                Get-DattoRMMAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            }
            finally {
                $env:DATTORMM_API_KEY   = $SavedPublic
                $env:DATTORMM_API_SECRET_KEY   = $SavedSecret
            }
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Import-DattoRMMModuleSettings -DattoRMMConfPath $ExportPath -DattoRMMConfFile 'config.psd1' -SkipRequestToken } | Should -Not -Throw
        }

        It "Imports a 1.x configuration file that stores the API path with the version" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            "@{`n    DattoRMMModuleBaseUri = 'https://merlot-api.centrastage.net'`n    DattoRMMModuleBaseApiUri = '/api/v2'`n}" | Out-File -FilePath (Join-Path -Path $ExportPath -ChildPath 'legacy.psd1') -Force
            Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -DattoRMMConfigFile 'legacy.psd1'
            Get-DattoRMMBaseURI -AndApiUri | Should -Be 'https://merlot-api.centrastage.net/api'
        }

        It "Warns when the base uri environment variable is not valid" {
            $SavedBase = $env:DATTORMM_BASE_URI
            try {
                $env:DATTORMM_BASE_URI = 'http://insecure.example.org'
                Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningVariable envWarning -WarningAction SilentlyContinue
                $EnvWarning | Should -Not -BeNullOrEmpty
                Get-DattoRMMBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            }
            finally { $env:DATTORMM_BASE_URI = $SavedBase }
        }

    }

    Context "[ Remove-DattoRMMModuleSettings ] testing function" {

        It "Warns when the configuration folder does not exist" {
            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WhatIf
            Test-Path -Path $ExportPath | Should -BeTrue
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-DattoRMMAPIKey -ModuleName $ModuleName { }
            Mock Remove-DattoRMMBaseURI -ModuleName $ModuleName { }

            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-DattoRMMAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-DattoRMMBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-DattoRMMAPIKey -ModuleName $ModuleName { }
            Mock Remove-DattoRMMBaseURI -ModuleName $ModuleName { }

            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-DattoRMMAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-DattoRMMBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Removes the configuration folder" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath | Out-Null
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Removes the module variables with -AndVariables" {
            Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
            Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey '12345'
            New-Item -Path $ExportPath -ItemType Directory -Force > $null

            Remove-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -AndVariables | Out-Null

            Get-DattoRMMBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-DattoRMMAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Remove-DattoRMMAPIKey -WarningAction SilentlyContinue
        Remove-DattoRMMBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    }

    It "Encrypts & restores the API secret key without mocks" {
        Add-DattoRMMBaseURI -BaseURI 'https://api.example.org'
        Add-DattoRMMAPIKey -ApiKey 'public123' -ApiSecretKey 'dpapi-token'

        Export-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath -WarningAction SilentlyContinue
        Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-token'

        Remove-DattoRMMAPIKey
        Remove-DattoRMMBaseURI
        Import-DattoRMMModuleSettings -DattoRMMConfigPath $ExportPath

        (Get-DattoRMMAPIKey -AsPlainText).ApiSecretKey | Should -Be 'dpapi-token'
        Get-DattoRMMBaseURI | Should -Be 'https://api.example.org'
    }

}
