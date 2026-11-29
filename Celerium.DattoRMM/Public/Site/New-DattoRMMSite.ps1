function New-DattoRMMSite {
<#
    .SYNOPSIS
        Creates a new site in the authenticated user's account

    .DESCRIPTION
        The New-DattoRMMSite cmdlet invokes the PUT method of the /v2/site endpoint (Creates a new site in the authenticated user's account)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER Name
        The name of the item

    .PARAMETER Description
        The description of the site

    .PARAMETER Notes
        The notes of the site

    .PARAMETER OnDemand
        Creates an on-demand site

    .PARAMETER SplashtopAutoInstall
        Installs Splashtop automatically on the devices of the site

    .PARAMETER ProxySettings
        Site's Proxy Settings

        Accepts a hashtable with the following properties:
        - host (string)
        - password (string)
        - port (integer)
        - type (string)
        - username (string)

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMSite -Name 'Example' -WhatIf

        Shows the PUT request to the /v2/site endpoint without sending it

    .EXAMPLE
        New-DattoRMMSite -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/site

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/New-DattoRMMSite.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Description,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [Alias('Note')]
        [string]$Notes,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [switch]$OnDemand,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [switch]$SplashtopAutoInstall,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [hashtable]$ProxySettings,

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

        $ResourceUri = "/v2/site"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Name', 'Description', 'Notes', 'OnDemand', 'SplashtopAutoInstall', 'ProxySettings', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Name')) { $HasData = $true; $RequestData['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Description')) { $HasData = $true; $RequestData['description'] = $Description }
            if ($PSBoundParameters.ContainsKey('Notes')) { $HasData = $true; $RequestData['notes'] = $Notes }
            if ($PSBoundParameters.ContainsKey('OnDemand')) { $HasData = $true; $RequestData['onDemand'] = $OnDemand.IsPresent }
            if ($PSBoundParameters.ContainsKey('SplashtopAutoInstall')) { $HasData = $true; $RequestData['splashtopAutoInstall'] = $SplashtopAutoInstall.IsPresent }
            if ($PSBoundParameters.ContainsKey('ProxySettings')) { $HasData = $true; $RequestData['proxySettings'] = $ProxySettings }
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
