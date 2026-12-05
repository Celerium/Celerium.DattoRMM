function New-DattoRMMAccountVariable {
<#
    .SYNOPSIS
        Creates an account variable

    .DESCRIPTION
        The New-DattoRMMAccountVariable cmdlet invokes the PUT method of the /v2/account/variable endpoint (Creates an account variable)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER Name
        Variable name

    .PARAMETER Value
        Variable value

    .PARAMETER Masked
        Variable masking (hiding)

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMAccountVariable -WhatIf

        Shows the PUT request to the /v2/account/variable endpoint without sending it

    .EXAMPLE
        New-DattoRMMAccountVariable -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/account/variable

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/New-DattoRMMAccountVariable.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Name,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Value,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [switch]$Masked,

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

        $ResourceUri = "/v2/account/variable"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Name', 'Value', 'Masked', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Name')) { $HasData = $true; $RequestData['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Value')) { $HasData = $true; $RequestData['value'] = $Value }
            if ($PSBoundParameters.ContainsKey('Masked')) { $HasData = $true; $RequestData['masked'] = $Masked.IsPresent }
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
