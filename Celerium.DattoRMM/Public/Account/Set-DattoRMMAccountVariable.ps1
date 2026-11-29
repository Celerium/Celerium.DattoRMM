function Set-DattoRMMAccountVariable {
<#
    .SYNOPSIS
        Updates the account variable identified by the given variable Id

    .DESCRIPTION
        The Set-DattoRMMAccountVariable cmdlet invokes the POST method of the /v2/account/variable/{variableId} endpoint (Updates the account variable identified by the given variable Id)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER VariableId
        The ID of the variable

    .PARAMETER Name
        Variable name

    .PARAMETER Value
        Variable value

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMAccountVariable -VariableId 12345 -WhatIf

        Shows the POST request to the /v2/account/variable/{variableId} endpoint without sending it

    .EXAMPLE
        Set-DattoRMMAccountVariable -VariableId 12345 -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/account/variable/{variableId}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Set-DattoRMMAccountVariable.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$VariableId,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Name,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Value,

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

        $ResourceUri = "/v2/account/variable/$([System.Uri]::EscapeDataString($VariableId))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'VariableId', 'Name', 'Value', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Name')) { $HasData = $true; $RequestData['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Value')) { $HasData = $true; $RequestData['value'] = $Value }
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
