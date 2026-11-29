function Add-DattoRMMBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Datto RMM API connection

    .DESCRIPTION
        The Add-DattoRMMBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Datto RMM accounts are hosted on different platforms (Pinotage, Merlot, Concord, Vidal,
        Zinfandel, & Syrah) & each platform has its own API URI. The API URI of an account is shown
        in the Datto RMM web portal under Setup > Global Settings > Access Control

        Only the scheme and host of the URL are kept. The URL of the Datto RMM web portal
        (https://<platform>.rmm.datto.com) is converted to the API URI of the platform
        (https://<platform>-api.centrastage.net)

        Any cached access token is removed because a token is only valid for its platform

    .PARAMETER BaseUri
        Sets the base URI for the Datto RMM API connection

        The URL must use https

    .PARAMETER BaseApiUri
        Sets the API path that is added to the base URI

        The API version (/v2) is part of the path of each function, a trailing version
        such as /api/v2 (the 1.x default) is removed

        Default value: /api

    .PARAMETER DataCenter
        Defines the platform (data center) of the Datto RMM account, which sets a predefined base URI

        Allowed values:
        'Pinotage', 'Merlot', 'Concord', 'Vidal', 'Zinfandel', 'Syrah'

        Pinotage    = https://pinotage-api.centrastage.net
        Merlot      = https://merlot-api.centrastage.net
        Concord     = https://concord-api.centrastage.net
        Vidal       = https://vidal-api.centrastage.net
        Zinfandel   = https://zinfandel-api.centrastage.net
        Syrah       = https://syrah-api.centrastage.net

    .EXAMPLE
        Add-DattoRMMBaseURI -DataCenter Zinfandel

        The base URI will use https://zinfandel-api.centrastage.net

    .EXAMPLE
        Add-DattoRMMBaseURI -BaseUri 'https://zinfandel.rmm.datto.com'

        The web portal URL is converted & the base URI will use https://zinfandel-api.centrastage.net

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-DattoRMMBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'PreDefinedUri')]
    [Alias('Set-DattoRMMBaseURI')]
    Param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri,

        [Parameter(Mandatory = $false)]
        [AllowEmptyString()]
        [string]$BaseApiUri = '/api',

        [Parameter(Mandatory = $true, ParameterSetName = 'PreDefinedUri')]
        [ValidateSet('Pinotage', 'Merlot', 'Concord', 'Vidal', 'Zinfandel', 'Syrah')]
        [Alias('Platform')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'PreDefinedUri') {
            $BaseUri = "https://$($DataCenter.ToLowerInvariant())-api.centrastage.net"
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseUri ] is not valid, it must be an absolute https url such as https://zinfandel-api.centrastage.net"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Authority)

        # The web portal url of a platform is converted to the API url of the platform
        if ($ParsedUri.Host -match '^(?<Platform>[a-z0-9]+)\.rmm\.datto\.com$') {
            $NormalizedUri = "https://$($Matches['Platform'])-api.centrastage.net"
        }

        # The API version is part of the path of every function
        $NormalizedApiUri = ('/' + $BaseApiUri.Trim().Trim('/')) -replace '/v\d+$', ''
        if ($NormalizedApiUri -eq '/') { $NormalizedApiUri = '' }

        Write-Verbose "Using URI: [ $NormalizedUri$NormalizedApiUri ]"
        Set-Variable -Name 'DattoRMMModuleBaseUri'      -Value $NormalizedUri       -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoRMMModuleBaseApiUri'   -Value $NormalizedApiUri    -Option ReadOnly -Scope Global -Force

        # A token is only valid for the platform that issued it
        Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue

    }

    end {}

}
