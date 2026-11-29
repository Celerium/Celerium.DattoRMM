function Get-DattoRMMAlert {
<#
    .SYNOPSIS
        Fetches data of the alert identified by the given alert Uid

    .DESCRIPTION
        The Get-DattoRMMAlert cmdlet invokes the GET method of the /v2/alert/{alertUid} endpoint (Fetches data of the alert identified by the given alert Uid)

    .PARAMETER AlertUid
        The UID of the alert

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/alert/{alertUid} endpoint

    .NOTES
        Endpoint : GET /v2/alert/{alertUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Alert/Get-DattoRMMAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$AlertUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
