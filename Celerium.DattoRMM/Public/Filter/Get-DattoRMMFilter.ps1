function Get-DattoRMMFilter {
<#
    .SYNOPSIS
        Fetches the default device filters / Fetches the custom device filters for the user (using administrator role)

    .DESCRIPTION
        -FilterType Default - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/default-filters endpoint (Fetches the default device filters)

        -FilterType Custom - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/custom-filters endpoint (Fetches the custom device filters for the user (using administrator role))

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER FilterType
        Defines which device filters are returned

        Default = GET /v2/filter/default-filters
        Custom = GET /v2/filter/custom-filters
        All = every endpoint above, the results are returned one after the other

        Default value: Default

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMFilter

        Returns the result of the /v2/filter/default-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/filter/default-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -AllResults

        Returns every item from the /v2/filter/default-filters endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom

        Returns the result of the /v2/filter/custom-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/filter/custom-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom -AllResults

        Returns every item from the /v2/filter/custom-filters endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMFilter -FilterType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/filter/default-filters
        Endpoint : GET /v2/filter/custom-filters

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Filter/Get-DattoRMMFilter.html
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
        [ValidateSet('All', 'Default', 'Custom')]
        [string]$FilterType = 'Default',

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

        $ResourceUris = switch ($FilterType) {
            'All' { "/v2/filter/default-filters", "/v2/filter/custom-filters" }
            'Default' { "/v2/filter/default-filters" }
            'Custom' { "/v2/filter/custom-filters" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'FilterType'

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
