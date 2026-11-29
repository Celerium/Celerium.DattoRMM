function Get-DattoRMMAccountComponent {
<#
    .SYNOPSIS
        Fetches the components records of the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountComponent cmdlet invokes the GET method of the /v2/account/components endpoint (Fetches the components records of the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountComponent

        Returns the result of the /v2/account/components endpoint

    .EXAMPLE
        Get-DattoRMMAccountComponent -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/components endpoint

    .EXAMPLE
        Get-DattoRMMAccountComponent -AllResults

        Returns every item from the /v2/account/components endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/components

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountComponent.html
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

        $ResourceUri = "/v2/account/components"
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
