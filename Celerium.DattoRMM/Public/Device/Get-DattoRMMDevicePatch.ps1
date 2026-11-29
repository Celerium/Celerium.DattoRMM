function Get-DattoRMMDevicePatch {
<#
    .SYNOPSIS
        Fetches the patches of the device identified by the given device Uid

    .DESCRIPTION
        The Get-DattoRMMDevicePatch cmdlet invokes the GET method of the /v2/device/{deviceUid}/patches endpoint (Fetches the patches of the device identified by the given device Uid)

        Returns a paginated list of patches for the device. The optional installStatus parameter filters results by INSTALLED, APPROVED_PENDING or NOT_APPROVED. When omitted, all patches for the device are returned.

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER InstallStatus
        Returns only the patches with the defined install status

        Allowed values:
        'INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/device/{deviceUid}/patches endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}/patches

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevicePatch.html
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
        [ValidateSet('INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED')]
        [string]$InstallStatus,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/patches"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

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
