function Get-DattoRMMAccessToken {
<#
    .SYNOPSIS
        Gets the cached Datto RMM access token

    .DESCRIPTION
        The Get-DattoRMMAccessToken cmdlet gets the cached OAuth access token from the
        DattoRMMModuleAccessToken global variable

        The token is requested automatically by the first API call, use Request-DattoRMMAccessToken
        to request a token manually

    .EXAMPLE
        Get-DattoRMMAccessToken

        Returns the cached access token & the time (UTC) it expires

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAccessToken.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoRMMModuleAccessToken.access_token) { $DattoRMMModuleAccessToken }
        else { Write-Warning "The Datto RMM access token is not set. The token is requested by the first API call or with Request-DattoRMMAccessToken" }

    }

    end {}

}
