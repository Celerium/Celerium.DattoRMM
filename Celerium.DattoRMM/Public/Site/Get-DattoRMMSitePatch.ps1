function Get-DattoRMMSitePatch {
<#
    .SYNOPSIS
        Fetches the patches of all devices in the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSitePatch cmdlet invokes the GET method of the /v2/site/{siteUid}/patches endpoint (Fetches the patches of all devices in the site identified by the given site Uid)

        Returns a paginated list of patches aggregated across the site's devices. When the optional installStatus parameter is omitted, a single patch may appear up to three times - once per bucket (INSTALLED/APPROVED_PENDING/NOT_APPROVED) it has devices in, each with its own totalDevices count.

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER InstallStatus
        Returns only the patches with the defined install status

        Allowed values:
        'INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/patches endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/patches

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSitePatch.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [ValidateSet('INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED')]
        [string]$InstallStatus,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/patches"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
