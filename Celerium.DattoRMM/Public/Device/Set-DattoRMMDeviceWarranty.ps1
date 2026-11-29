function Set-DattoRMMDeviceWarranty {
<#
    .SYNOPSIS
        Sets the warranty of a device identified by the given device Uid

    .DESCRIPTION
        The Set-DattoRMMDeviceWarranty cmdlet invokes the POST method of the /v2/device/{deviceUid}/warranty endpoint (Sets the warranty of a device identified by the given device Uid)

        The warrantyDate field should be a ISO 8601 string with this format: yyyy-mm-dd. The warranty date can also be set to null.

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER WarrantyDate
        The warranty expiration date in the format yyyy-MM-dd, an empty value removes the warranty date

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMDeviceWarranty -DeviceUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the POST request to the /v2/device/{deviceUid}/warranty endpoint without sending it

    .EXAMPLE
        Set-DattoRMMDeviceWarranty -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/device/{deviceUid}/warranty

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Set-DattoRMMDeviceWarranty.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$WarrantyDate,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/warranty"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'WarrantyDate', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('WarrantyDate')) { $HasData = $true; $RequestData['warrantyDate'] = $WarrantyDate }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
