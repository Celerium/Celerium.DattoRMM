function Set-DattoRMMSiteProxy {
<#
    .SYNOPSIS
        Creates/updates the proxy settings for the site identified by the given site Uid

    .DESCRIPTION
        The Set-DattoRMMSiteProxy cmdlet invokes the POST method of the /v2/site/{siteUid}/settings/proxy endpoint (Creates/updates the proxy settings for the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER ProxyHost
        The host name or IP address of the proxy server

    .PARAMETER Password
        The password that is used to authenticate with the proxy server

    .PARAMETER Port
        The port of the proxy server

    .PARAMETER Type
        The type of proxy server

        Allowed values:
        'http', 'socks4', 'socks5'

    .PARAMETER Username
        The user name that is used to authenticate with the proxy server

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMSiteProxy -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the POST request to the /v2/site/{siteUid}/settings/proxy endpoint without sending it

    .EXAMPLE
        Set-DattoRMMSiteProxy -SiteUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/site/{siteUid}/settings/proxy

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Set-DattoRMMSiteProxy.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [Alias('host')]
        [string]$ProxyHost,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Password,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [int64]$Port,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [ValidateSet('http', 'socks4', 'socks5')]
        [string]$Type,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Username,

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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/settings/proxy"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'ProxyHost', 'Password', 'Port', 'Type', 'Username', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('ProxyHost')) { $HasData = $true; $RequestData['host'] = $ProxyHost }
            if ($PSBoundParameters.ContainsKey('Password')) { $HasData = $true; $RequestData['password'] = $Password }
            if ($PSBoundParameters.ContainsKey('Port')) { $HasData = $true; $RequestData['port'] = $Port }
            if ($PSBoundParameters.ContainsKey('Type')) { $HasData = $true; $RequestData['type'] = $Type }
            if ($PSBoundParameters.ContainsKey('Username')) { $HasData = $true; $RequestData['username'] = $Username }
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
