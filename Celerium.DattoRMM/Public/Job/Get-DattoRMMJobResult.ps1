function Get-DattoRMMJobResult {
<#
    .SYNOPSIS
        Fetches job results of the job identified by the job Uid for device identified by the device Uid / Fetches data of the job's StdErr identified by the given job Uid and device Uid / Fetches data of the job's StdOut identified by the given job Uid and device Uid

    .DESCRIPTION
        Parameter set [ Result ] - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid} endpoint (Fetches job results of the job identified by the job Uid for device identified by the device Uid)

        Parameter set [ StdErr ] (-StdErr) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

        Parameter set [ StdOut ] (-StdOut) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

    .PARAMETER JobUid
        The UID of the job

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER StdErr
        Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

    .PARAMETER StdOut
        Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdErr

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdOut

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint

    .NOTES
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stderr
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stdout

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJobResult.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Result')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Result')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdErr')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdOut')]
        [ValidateNotNullOrEmpty()]
        [string]$JobUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Result')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdErr')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdOut')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'StdErr')]
        [switch]$StdErr,

        [Parameter(Mandatory = $true, ParameterSetName = 'StdOut')]
        [switch]$StdOut,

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
            'Result' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
            }
            'StdErr' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))/stderr"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
            }
            'StdOut' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))/stdout"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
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
