function Get-DattoRMMAccountDnetSiteMapping {
<#
    .SYNOPSIS
        Fetches the sites records with its mapped dnet network id for the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountDnetSiteMapping cmdlet invokes the GET method of the /v2/account/dnet-site-mappings endpoint (Fetches the sites records with its mapped dnet network id for the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping

        Returns the result of the /v2/account/dnet-site-mappings endpoint

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/dnet-site-mappings endpoint

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping -AllResults

        Returns every item from the /v2/account/dnet-site-mappings endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/dnet-site-mappings

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountDnetSiteMapping.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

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

        $ResourceUri = "/v2/account/dnet-site-mappings"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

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
