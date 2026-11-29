function Remove-DattoRMMSiteVariable {
<#
    .SYNOPSIS
        Deletes the site variable identified by the given site Uid and variable Id

    .DESCRIPTION
        The Remove-DattoRMMSiteVariable cmdlet invokes the DELETE method of the /v2/site/{siteUid}/variable/{variableId} endpoint (Deletes the site variable identified by the given site Uid and variable Id)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER VariableId
        The ID of the variable

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Remove-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -VariableId 12345 -WhatIf

        Shows the DELETE request to the /v2/site/{siteUid}/variable/{variableId} endpoint without sending it

    .NOTES
        Endpoint : DELETE /v2/site/{siteUid}/variable/{variableId}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Remove-DattoRMMSiteVariable.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/variable/$([System.Uri]::EscapeDataString($VariableId))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'VariableId'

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
