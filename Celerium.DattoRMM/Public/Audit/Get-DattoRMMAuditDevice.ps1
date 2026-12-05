function Get-DattoRMMAuditDevice {
<#
    .SYNOPSIS
        Fetches audit data of the generic device identified the given device Uid / Fetches audited software of the generic device identified the given device Uid / Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX

    .DESCRIPTION
        Parameter set [ ByDeviceUid ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid} endpoint (Fetches audit data of the generic device identified the given device Uid)

        The device class must be of type "device".

        Parameter set [ Software ] (-Software) - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

        The device class must be of type "device".

        Parameter set [ ByMacAddress ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/macAddress/{macAddress} endpoint (Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX)

        The device class must be of type "device".

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER MacAddress
        The MAC address of the device in the format XXXXXXXXXXXX

    .PARAMETER Software
        Uses the GET /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/audit/device/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software

        Returns the result of the /v2/audit/device/{deviceUid}/software endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/audit/device/{deviceUid}/software endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -AllResults

        Returns every item from the /v2/audit/device/{deviceUid}/software endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMAuditDevice -MacAddress '001122334455'

        Returns the result of the /v2/audit/device/macAddress/{macAddress} endpoint

    .NOTES
        Endpoint : GET /v2/audit/device/{deviceUid}
        Endpoint : GET /v2/audit/device/{deviceUid}/software
        Endpoint : GET /v2/audit/device/macAddress/{macAddress}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByDeviceUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDeviceUid')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Software')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByMacAddress')]
        [ValidateNotNullOrEmpty()]
        [string]$MacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $true, ParameterSetName = 'Software')]
        [switch]$Software,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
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
            'ByDeviceUid' {
                $ResourceUri = "/v2/audit/device/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Software'
            }
            'Software' {
                $ResourceUri = "/v2/audit/device/$([System.Uri]::EscapeDataString($DeviceUid))/software"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Software'
            }
            'ByMacAddress' {
                $ResourceUri = "/v2/audit/device/macAddress/$([System.Uri]::EscapeDataString($MacAddress))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'MacAddress', 'Software'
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
