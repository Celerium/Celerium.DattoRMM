function Remove-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Removes the API key, secret key, & access token from the global variables

    .DESCRIPTION
        The Remove-DattoRMMAPIKey cmdlet removes the API key, secret key, & the cached
        access token from the global variables

    .EXAMPLE
        Remove-DattoRMMAPIKey

        Removes the API key, secret key, & access token from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Remove-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoRMMModuleApiKey -or [bool]$DattoRMMModuleApiSecretKey -or [bool]$DattoRMMModuleAccessToken) {
            if ($PSCmdlet.ShouldProcess('DattoRMMModuleApiKey, DattoRMMModuleApiSecretKey, DattoRMMModuleAccessToken')) {
                Remove-Variable -Name 'DattoRMMModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoRMMModuleApiSecretKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Datto RMM API keys are not set. Nothing to remove" }

    }

    end {}

}
