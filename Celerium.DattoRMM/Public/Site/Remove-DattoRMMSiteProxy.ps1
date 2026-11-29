function Remove-DattoRMMSiteProxy {
<#
    .SYNOPSIS
        Deletes site proxy settings for the site identified by the given site Uid

    .DESCRIPTION
        The Remove-DattoRMMSiteProxy cmdlet invokes the DELETE method of the /v2/site/{siteUid}/settings/proxy endpoint (Deletes site proxy settings for the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Remove-DattoRMMSiteProxy -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the DELETE request to the /v2/site/{siteUid}/settings/proxy endpoint without sending it

    .NOTES
        Endpoint : DELETE /v2/site/{siteUid}/settings/proxy

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Remove-DattoRMMSiteProxy.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/settings/proxy"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
