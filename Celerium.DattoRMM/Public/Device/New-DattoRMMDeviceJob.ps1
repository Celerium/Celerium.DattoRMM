function New-DattoRMMDeviceJob {
<#
    .SYNOPSIS
        Creates a quick job on the device identified by the given device Uid

    .DESCRIPTION
        The New-DattoRMMDeviceJob cmdlet invokes the PUT method of the /v2/device/{deviceUid}/quickjob endpoint (Creates a quick job on the device identified by the given device Uid)

        The quick job runs the defined component on the device

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER JobName
        The name of the quick job

    .PARAMETER JobComponent
        Job component request data

        Accepts a hashtable with the following properties:
        - componentUid (string) - Component UID. List of components for the account could be retrieved via account resource
        - variables (array)

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMDeviceJob -DeviceUid '00000000-0000-0000-0000-000000000000' -JobName 'Example' -JobComponent @{} -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/quickjob endpoint without sending it

    .EXAMPLE
        New-DattoRMMDeviceJob -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/quickjob

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/New-DattoRMMDeviceJob.html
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
        [string]$JobName,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [hashtable]$JobComponent,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/quickjob"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'JobName', 'JobComponent', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('JobName')) { $HasData = $true; $RequestData['jobName'] = $JobName }
            if ($PSBoundParameters.ContainsKey('JobComponent')) { $HasData = $true; $RequestData['jobComponent'] = $JobComponent }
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
