function Reset-DattoRMMUserApiKey {
<#
    .SYNOPSIS
        Resets the authenticated user's API access and secret keys

    .DESCRIPTION
        The Reset-DattoRMMUserApiKey cmdlet invokes the POST method of the /v2/user/resetApiKeys endpoint (Resets the authenticated user's API access and secret keys)

        The current API keys stop working immediately. The new keys are returned & must be added with Add-DattoRMMAPIKey before any other request can be made

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Reset-DattoRMMUserApiKey -WhatIf

        Shows the POST request to the /v2/user/resetApiKeys endpoint without sending it

    .NOTES
        Endpoint : POST /v2/user/resetApiKeys

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/User/Reset-DattoRMMUserApiKey.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/user/resetApiKeys"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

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
