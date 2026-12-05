function Get-DattoRMMAuditESXI {
<#
    .SYNOPSIS
        Fetches audit data of the ESXi host identified the given device Uid

    .DESCRIPTION
        The Get-DattoRMMAuditESXI cmdlet invokes the GET method of the /v2/audit/esxihost/{deviceUid} endpoint (Fetches audit data of the ESXi host identified the given device Uid)

        The device class must be of type "esxihost".

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAuditESXI -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/audit/esxihost/{deviceUid} endpoint

    .NOTES
        Endpoint : GET /v2/audit/esxihost/{deviceUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditESXI.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/audit/esxihost/$([System.Uri]::EscapeDataString($DeviceUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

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
