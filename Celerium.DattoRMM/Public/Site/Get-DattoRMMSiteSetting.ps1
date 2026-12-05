function Get-DattoRMMSiteSetting {
<#
    .SYNOPSIS
        Fetches settings of the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSiteSetting cmdlet invokes the GET method of the /v2/site/{siteUid}/settings endpoint (Fetches settings of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteSetting -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/settings endpoint

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/settings

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteSetting.html
#>

    [CmdletBinding()]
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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/settings"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
