function Import-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Imports the DattoRMM BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-DattoRMMModuleSettings cmdlet imports the DattoRMM BaseURI, API, & JSON configuration
        information stored in the DattoRMM configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

        The DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER DattoRMMConfigPath
        Define the location to store the DattoRMM configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigFile
        Define the name of the DattoRMM configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER SkipRequestToken
        Kept for compatibility with 1.x, no access token is requested when the settings are imported

        The access token is requested by the first API call

    .EXAMPLE
        Import-DattoRMMModuleSettings

        Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the DattoRMM configuration file is:
            $env:USERPROFILE\Celerium.DattoRMM\config.psd1

    .EXAMPLE
        Import-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the DattoRMM configuration file in this example is:
            C:\Celerium.DattoRMM\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Import-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [Alias('DattoRMMConfFile')]
        [string]$DattoRMMConfigFile = 'config.psd1',

        [Parameter()]
        [switch]$SkipRequestToken
    )

    begin {

        $DattoRMMConfig = Join-Path -Path $DattoRMMConfigPath -ChildPath $DattoRMMConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        # The access token is requested by the first API call, no request is made when the module is imported
        if ($SkipRequestToken) { Write-Verbose 'The access token is requested by the first API call, -SkipRequestToken is no longer needed' }

        Set-Variable -Name "DattoRMMModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "DattoRMMModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $DattoRMMConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $DattoRMMConfig -ErrorAction Stop

                # A 1.x configuration file stores the API path with the version (/api/v2), Add-DattoRMMBaseURI removes the version
                if ($TempConfig.DattoRMMModuleBaseUri) {
                    $BaseApiUri = if ($null -ne $TempConfig.DattoRMMModuleBaseApiUri) { "$($TempConfig.DattoRMMModuleBaseApiUri)" } else { '/api' }
                    Add-DattoRMMBaseURI -BaseUri $TempConfig.DattoRMMModuleBaseUri -BaseApiUri $BaseApiUri
                }

                if ($TempConfig.DattoRMMModuleJSONConversionDepth) {
                    Set-Variable -Name "DattoRMMModuleJSONConversionDepth" -Value ([int]$TempConfig.DattoRMMModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.DattoRMMModuleApiKey) {
                    Set-Variable -Name "DattoRMMModuleApiKey"        -Value $TempConfig.DattoRMMModuleApiKey -Option ReadOnly -Scope Global -Force
                }

                if ($TempConfig.DattoRMMModuleApiSecretKey) {
                    $SecretKey = ConvertTo-SecureString $TempConfig.DattoRMMModuleApiSecretKey
                    Set-Variable -Name "DattoRMMModuleApiSecretKey"  -Value $SecretKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.DattoRMM Module configuration loaded successfully from [ $DattoRMMConfig ]"
            }
            catch {
                Write-Warning "The Celerium.DattoRMM Module configuration at [ $DattoRMMConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $DattoRMMConfig ] run Add-DattoRMMAPIKey & Add-DattoRMMBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:DATTORMM_BASE_URI) {
            try { Add-DattoRMMBaseURI -BaseUri $env:DATTORMM_BASE_URI }
            catch { Write-Warning "The DATTORMM_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:DATTORMM_API_KEY -and $env:DATTORMM_API_SECRET_KEY) {
            Add-DattoRMMAPIKey -ApiKey $env:DATTORMM_API_KEY -ApiSecretKey $env:DATTORMM_API_SECRET_KEY
        }
        elseif ($env:DATTORMM_API_KEY -or $env:DATTORMM_API_SECRET_KEY) {
            Write-Warning 'Both the DATTORMM_API_KEY & DATTORMM_API_SECRET_KEY environment variables must be set, the API keys were not loaded from the environment'
        }

    }

    end {}

}
