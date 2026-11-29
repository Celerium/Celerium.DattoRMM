function Get-DattoRMMSystem {
<#
    .SYNOPSIS
        Fetches the system status (start date, status and version) / Fetches the pagination configurations / Fetches the request rate status for the authenticated user's account

    .DESCRIPTION
        Parameter set [ Status ] (-Status) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/status endpoint (Fetches the system status (start date, status and version))

        An API access token is not necessary.

        Parameter set [ Pagination ] (-Pagination) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/pagination endpoint (Fetches the pagination configurations)

        Parameter set [ RequestRate ] (-RequestRate) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

    .PARAMETER Status
        Uses the GET /v2/system/status endpoint (Fetches the system status (start date, status and version))

        This is the default, the switch is optional

    .PARAMETER Pagination
        Uses the GET /v2/system/pagination endpoint (Fetches the pagination configurations)

    .PARAMETER RequestRate
        Uses the GET /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSystem

        Returns the result of the /v2/system/status endpoint

    .EXAMPLE
        Get-DattoRMMSystem -Pagination

        Returns the result of the /v2/system/pagination endpoint

    .EXAMPLE
        Get-DattoRMMSystem -RequestRate

        Returns the result of the /v2/system/request_rate endpoint

    .NOTES
        Endpoint : GET /v2/system/status
        Endpoint : GET /v2/system/pagination
        Endpoint : GET /v2/system/request_rate

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/System/Get-DattoRMMSystem.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Status')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Status')]
        [switch]$Status,

        [Parameter(Mandatory = $true, ParameterSetName = 'Pagination')]
        [switch]$Pagination,

        [Parameter(Mandatory = $true, ParameterSetName = 'RequestRate')]
        [switch]$RequestRate,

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
            'Status' {
                $ResourceUri = "/v2/system/status"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
            'Pagination' {
                $ResourceUri = "/v2/system/pagination"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
            'RequestRate' {
                $ResourceUri = "/v2/system/request_rate"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
        }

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
