function Get-DattoRMMBaseURI {
<#
    .SYNOPSIS
        Shows the Datto RMM base URI

    .DESCRIPTION
        The Get-DattoRMMBaseURI cmdlet shows the Datto RMM base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the API path (/api)

    .EXAMPLE
        Get-DattoRMMBaseURI

        Shows the Datto RMM base URI value defined in the global variable

    .EXAMPLE
        Get-DattoRMMBaseURI -AndApiUri

        Shows the Datto RMM base URI value with the API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$DattoRMMModuleBaseUri) {
            if ($AndApiUri) { $DattoRMMModuleBaseUri + $DattoRMMModuleBaseApiUri }
            else { $DattoRMMModuleBaseUri }
        }
        else { Write-Warning "The Datto RMM base URI is not set. Run Add-DattoRMMBaseURI to set the base URI." }

    }

    end {}

}
