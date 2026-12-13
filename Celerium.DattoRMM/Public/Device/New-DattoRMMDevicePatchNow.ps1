function New-DattoRMMDevicePatchNow {
<#
    .SYNOPSIS
        Execute Patch Now action against selected Patch Management Policy on the device identified by given device Uid

    .DESCRIPTION
        The New-DattoRMMDevicePatchNow cmdlet invokes the PUT method of the /v2/device/{deviceUid}/patch-now endpoint (Execute Patch Now action against selected Patch Management Policy on the device identified by given device Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER PolicyUid
        UID of the Patch Management policy to run

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMDevicePatchNow -DeviceUid '00000000-0000-0000-0000-000000000000' -PolicyUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/patch-now endpoint without sending it

    .EXAMPLE
        New-DattoRMMDevicePatchNow -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/patch-now

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/New-DattoRMMDevicePatchNow.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [ValidateNotNullOrEmpty()]
        [string]$PolicyUid,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'Data')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/patch-now"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'PolicyUid', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('PolicyUid')) { $HasData = $true; $RequestData['policyUid'] = $PolicyUid }
        }

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
