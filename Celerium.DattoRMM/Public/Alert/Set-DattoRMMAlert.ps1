function Set-DattoRMMAlert {
<#
    .SYNOPSIS
        Resolves the alert identified by the given alert Uid / Alerts can no longer be muted, as of the 8.9.0 release / Alerts can no longer be un-muted, as of the 8.9.0 release

    .DESCRIPTION
        Parameter set [ Resolve ] - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/resolve endpoint (Resolves the alert identified by the given alert Uid)

        Parameter set [ Mute ] (-Mute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

        This endpoint is deprecated by Datto and may be removed in a future API version

        Parameter set [ Unmute ] (-Unmute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

        This endpoint is deprecated by Datto and may be removed in a future API version

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER AlertUid
        The UID of the alert

    .PARAMETER Mute
        Uses the POST /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

    .PARAMETER Unmute
        Uses the POST /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/resolve endpoint without sending it

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Mute -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/mute endpoint without sending it

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Unmute -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/unmute endpoint without sending it

    .NOTES
        Endpoint : POST /v2/alert/{alertUid}/resolve
        Endpoint : POST /v2/alert/{alertUid}/mute
        Endpoint : POST /v2/alert/{alertUid}/unmute

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Alert/Set-DattoRMMAlert.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Resolve', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Resolve')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Mute')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Unmute')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$AlertUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Mute')]
        [switch]$Mute,

        [Parameter(Mandatory = $true, ParameterSetName = 'Unmute')]
        [switch]$Unmute,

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
            'Resolve' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/resolve"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
            'Mute' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/mute"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
            'Unmute' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/unmute"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
