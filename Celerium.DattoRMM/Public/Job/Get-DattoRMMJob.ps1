function Get-DattoRMMJob {
<#
    .SYNOPSIS
        Fetches data of the job identified by the given job Uid / Fetches components of the job identified by the given job Uid

    .DESCRIPTION
        Parameter set [ ByJobUid ] - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid} endpoint (Fetches data of the job identified by the given job Uid)

        Parameter set [ Component ] (-Component) - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

    .PARAMETER JobUid
        The UID of the job

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Component
        Uses the GET /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/job/{jobUid} endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component

        Returns the result of the /v2/job/{jobUid}/components endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/job/{jobUid}/components endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -AllResults

        Returns every item from the /v2/job/{jobUid}/components endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/job/{jobUid}
        Endpoint : GET /v2/job/{jobUid}/components

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJob.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByJobUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByJobUid')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Component')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$JobUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $true, ParameterSetName = 'Component')]
        [switch]$Component,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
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
            'ByJobUid' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'Component'
            }
            'Component' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/components"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'Component'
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
