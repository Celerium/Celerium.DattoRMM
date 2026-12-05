function Get-DattoRMMSiteAlert {
<#
    .SYNOPSIS
        Fetches the open alerts of the site identified by the given site Uid / Fetches the resolved alerts of the site identified by the given site Uid

    .DESCRIPTION
        -AlertType Open - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/open endpoint (Fetches the open alerts of the site identified by the given site Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

        -AlertType Resolved - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/resolved endpoint (Fetches the resolved alerts of the site identified by the given site Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Muted
        Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

    .PARAMETER AlertType
        Defines which alerts are returned

        Open = GET /v2/site/{siteUid}/alerts/open
        Resolved = GET /v2/site/{siteUid}/alerts/resolved
        All = every endpoint above, the results are returned one after the other

        Default value: Open

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/alerts/open endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved

        Returns the result of the /v2/site/{siteUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -AllResults

        Returns every item from the /v2/site/{siteUid}/alerts/resolved endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/alerts/open
        Endpoint : GET /v2/site/{siteUid}/alerts/resolved

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteAlert.html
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
        [switch]$Muted,

        [Parameter(Mandatory = $false)]
        [ValidateSet('All', 'Open', 'Resolved')]
        [string]$AlertType = 'Open',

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

        $ResourceUris = switch ($AlertType) {
            'All' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/open", "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/resolved" }
            'Open' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/open" }
            'Resolved' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/resolved" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'AlertType'

        foreach ($ResourceUri in $ResourceUris) {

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

    }

    end {}

}
