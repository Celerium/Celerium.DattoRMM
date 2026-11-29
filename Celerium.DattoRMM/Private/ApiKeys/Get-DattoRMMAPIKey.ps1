function Get-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Gets the Datto RMM API key & secret key

    .DESCRIPTION
        The Get-DattoRMMAPIKey cmdlet gets the Datto RMM API key & secret key from
        the global variables and returns them as an object

        By default the secret key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API secret key in plain text

    .EXAMPLE
        Get-DattoRMMAPIKey

        Gets the API key & secret key and returns them as an object with the
        secret key as a SecureString

    .EXAMPLE
        Get-DattoRMMAPIKey -AsPlainText

        Gets the API key & secret key and returns them as an object with the
        secret key as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($DattoRMMModuleApiKey -and $DattoRMMModuleApiSecretKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($DattoRMMModuleApiSecretKey)
                    [PSCustomObject]@{
                        ApiKey          = $DattoRMMModuleApiKey
                        ApiSecretKey    = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                    }
                }
                else {
                    [PSCustomObject]@{
                        ApiKey          = $DattoRMMModuleApiKey
                        ApiSecretKey    = $DattoRMMModuleApiSecretKey
                    }
                }

            }
            else { Write-Warning "The Datto RMM API keys are not set. Run Add-DattoRMMAPIKey to set the API keys" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
