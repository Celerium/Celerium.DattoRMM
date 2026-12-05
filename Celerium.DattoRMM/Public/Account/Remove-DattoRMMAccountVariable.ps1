function Remove-DattoRMMAccountVariable {
<#
    .SYNOPSIS
        Deletes the account variable identified by the given variable Id

    .DESCRIPTION
        The Remove-DattoRMMAccountVariable cmdlet invokes the DELETE method of the /v2/account/variable/{variableId} endpoint (Deletes the account variable identified by the given variable Id)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER VariableId
        The ID of the variable

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Remove-DattoRMMAccountVariable -VariableId 12345 -WhatIf

        Shows the DELETE request to the /v2/account/variable/{variableId} endpoint without sending it

    .NOTES
        Endpoint : DELETE /v2/account/variable/{variableId}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Remove-DattoRMMAccountVariable.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$VariableId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/variable/$([System.Uri]::EscapeDataString($VariableId))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'VariableId'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
