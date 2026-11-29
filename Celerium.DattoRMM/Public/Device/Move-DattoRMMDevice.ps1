function Move-DattoRMMDevice {
<#
    .SYNOPSIS
        Moves a device from one site to another site

    .DESCRIPTION
        The Move-DattoRMMDevice cmdlet invokes the PUT method of the /v2/device/{deviceUid}/site/{siteUid} endpoint (Moves a device from one site to another site)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device to move to a different site

    .PARAMETER SiteUid
        The UID of the target site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Move-DattoRMMDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/site/{siteUid} endpoint without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/site/{siteUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Move-DattoRMMDevice.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/site/$([System.Uri]::EscapeDataString($SiteUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'SiteUid'

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
