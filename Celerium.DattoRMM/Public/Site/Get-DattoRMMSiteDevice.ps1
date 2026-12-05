function Get-DattoRMMSiteDevice {
<#
    .SYNOPSIS
        Fetches the devices records of the site identified by the given site Uid / Fetches the shortened devices records with network interface information of the site identified by the given site Uid

    .DESCRIPTION
        Parameter set [ Device ] - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices endpoint (Fetches the devices records of the site identified by the given site Uid)

        Parameter set [ NetworkInterface ] (-NetworkInterface) - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER FilterId
        Returns only the devices that match the defined device filter

    .PARAMETER NetworkInterface
        Uses the GET /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/devices endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/devices endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface

        Returns the result of the /v2/site/{siteUid}/devices/network-interface endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices/network-interface endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -AllResults

        Returns every item from the /v2/site/{siteUid}/devices/network-interface endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/devices
        Endpoint : GET /v2/site/{siteUid}/devices/network-interface

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Device')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'NetworkInterface')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [int64]$FilterId,

        [Parameter(Mandatory = $true, ParameterSetName = 'NetworkInterface')]
        [switch]$NetworkInterface,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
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

        switch ($PSCmdlet.ParameterSetName) {
            'Device' {
                $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/devices"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'NetworkInterface'
            }
            'NetworkInterface' {
                $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/devices/network-interface"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'NetworkInterface'
            }
        }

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
