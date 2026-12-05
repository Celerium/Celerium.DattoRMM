function New-DattoRMMSiteVariable {
<#
    .SYNOPSIS
        Creates a site variable in the site identified by the given site Uid

    .DESCRIPTION
        The New-DattoRMMSiteVariable cmdlet invokes the PUT method of the /v2/site/{siteUid}/variable endpoint (Creates a site variable in the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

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
        New-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v2/site/{siteUid}/variable endpoint without sending it

    .EXAMPLE
        New-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/site/{siteUid}/variable

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/New-DattoRMMSiteVariable.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/variable"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'Name', 'Value', 'Masked', 'Data'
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
