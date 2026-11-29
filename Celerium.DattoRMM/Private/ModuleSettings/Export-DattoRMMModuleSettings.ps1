function Export-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Exports the DattoRMM BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-DattoRMMModuleSettings cmdlet exports the DattoRMM BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTORMM_BASE_URI,
        DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables or a secret store instead

    .PARAMETER DattoRMMConfigPath
        Define the location to store the DattoRMM configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigFile
        Define the name of the DattoRMM configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-DattoRMMModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoRMM configuration file located at:
            $env:USERPROFILE\Celerium.DattoRMM\config.psd1

    .EXAMPLE
        Export-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoRMM configuration file located at:
            C:\Celerium.DattoRMM\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Export-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [Alias('DattoRMMConfFile')]
        [string]$DattoRMMConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables or a more secure & cross-platform storage method"
        }

        $DattoRMMConfig = Join-Path -Path $DattoRMMConfigPath -ChildPath $DattoRMMConfigFile

        $GlobalModuleVariables = @('DattoRMMModuleBaseUri', 'DattoRMMModuleBaseApiUri', 'DattoRMMModuleApiKey', 'DattoRMMModuleApiSecretKey', 'DattoRMMModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export DattoRMM Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $DattoRMMModuleApiSecretKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $DattoRMMConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $DattoRMMConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    DattoRMMModuleBaseUri             = '$($DattoRMMModuleBaseUri -replace "'","''")'
    DattoRMMModuleBaseApiUri     = '$($DattoRMMModuleBaseApiUri -replace "'","''")'
    DattoRMMModuleApiKey              = '$($DattoRMMModuleApiKey -replace "'","''")'
    DattoRMMModuleApiSecretKey        = '$SecureString'
    DattoRMMModuleJSONConversionDepth = '$DattoRMMModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $DattoRMMConfig -Force

    }

    end {}

}
