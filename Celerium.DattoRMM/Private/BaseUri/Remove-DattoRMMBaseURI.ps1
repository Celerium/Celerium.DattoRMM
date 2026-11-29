function Remove-DattoRMMBaseURI {
<#
    .SYNOPSIS
        Removes the Datto RMM base URI global variable

    .DESCRIPTION
        The Remove-DattoRMMBaseURI cmdlet removes the Datto RMM base URI, the API path,
        & the cached access token from the global variables

    .EXAMPLE
        Remove-DattoRMMBaseURI

        Removes the Datto RMM base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Remove-DattoRMMBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$DattoRMMModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('DattoRMMModuleBaseUri')) {
                    Remove-Variable -Name 'DattoRMMModuleBaseUri' -Scope Global -Force
                    Remove-Variable -Name 'DattoRMMModuleBaseApiUri' -Scope Global -Force -ErrorAction SilentlyContinue
                    Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue
                }
            }
            $false  { Write-Warning "The Datto RMM base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
