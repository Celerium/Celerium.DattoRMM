function Get-DattoRMMDevice {
<#
    .SYNOPSIS
        Fetches data of the device identified by the given device Uid / Fetches data of the device identified by the given device Id / Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX

    .DESCRIPTION
        Parameter set [ ByDeviceUid ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/{deviceUid} endpoint (Fetches data of the device identified by the given device Uid)

        Parameter set [ ById ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/id/{deviceId} endpoint (Fetches data of the device identified by the given device Id)

        Parameter set [ ByMacAddress ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/macAddress/{macAddress} endpoint (Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX)

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER DeviceId
        The ID of the device

    .PARAMETER MacAddress
        The MAC address of the device in the format XXXXXXXXXXXX

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDevice -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMDevice -DeviceId 12345

        Returns the result of the /v2/device/id/{deviceId} endpoint

    .EXAMPLE
        Get-DattoRMMDevice -MacAddress '001122334455'

        Returns the result of the /v2/device/macAddress/{macAddress} endpoint

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}
        Endpoint : GET /v2/device/id/{deviceId}
        Endpoint : GET /v2/device/macAddress/{macAddress}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByDeviceUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDeviceUid')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DeviceId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByMacAddress')]
        [ValidateNotNullOrEmpty()]
        [string]$MacAddress,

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
                $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'
            }
            'ById' {
                $ResourceUri = "/v2/device/id/$([System.Uri]::EscapeDataString($DeviceId))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceId'
            }
            'ByMacAddress' {
                $ResourceUri = "/v2/device/macAddress/$([System.Uri]::EscapeDataString($MacAddress))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'MacAddress'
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
