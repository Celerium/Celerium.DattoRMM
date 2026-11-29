function Get-DattoRMMDeviceAlert {
<#
    .SYNOPSIS
        Fetches the open alerts of the device identified by the given device Uid / Fetches the resolved alerts of the device identified by the given device Uid

    .DESCRIPTION
        -AlertType Open - The Get-DattoRMMDeviceAlert cmdlet invokes the GET method of the /v2/device/{deviceUid}/alerts/open endpoint (Fetches the open alerts of the device identified by the given device Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

        -AlertType Resolved - The Get-DattoRMMDeviceAlert cmdlet invokes the GET method of the /v2/device/{deviceUid}/alerts/resolved endpoint (Fetches the resolved alerts of the device identified by the given device Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Muted
        Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

    .PARAMETER AlertType
        Defines which alerts are returned

        Open = GET /v2/device/{deviceUid}/alerts/open
        Resolved = GET /v2/device/{deviceUid}/alerts/resolved
        All = every endpoint above, the results are returned one after the other

        Default value: Open

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/device/{deviceUid}/alerts/open endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved

        Returns the result of the /v2/device/{deviceUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -AllResults

        Returns every item from the /v2/device/{deviceUid}/alerts/resolved endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}/alerts/open
        Endpoint : GET /v2/device/{deviceUid}/alerts/resolved

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDeviceAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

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
            'All' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/open", "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/resolved" }
            'Open' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/open" }
            'Resolved' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/resolved" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'AlertType'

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
