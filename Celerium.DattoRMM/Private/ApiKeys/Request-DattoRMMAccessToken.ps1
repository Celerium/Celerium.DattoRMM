function Request-DattoRMMAccessToken {
<#
    .SYNOPSIS
        Requests an OAuth access token from the Datto RMM API

    .DESCRIPTION
        The Request-DattoRMMAccessToken cmdlet exchanges the API key & secret key for an
        OAuth bearer token (POST <BaseUri>/auth/oauth/token) that authenticates all API calls

        The token is cached in the DattoRMMModuleAccessToken global variable together with the
        time it expires. The cached token is returned until it expires (a new token is requested
        5 minutes before it expires), use -Force to always request a new token

        This is an internal function that is used by Invoke-DattoRMMRequest, it is not
        required to run it before calling other functions

    .PARAMETER BaseUri
        Defines the base URI of the Datto RMM API, such as https://zinfandel-api.centrastage.net

        By default the value defined by Add-DattoRMMBaseURI is used

    .PARAMETER ApiKey
        Defines the API key

        By default the value defined by Add-DattoRMMAPIKey is used

    .PARAMETER ApiSecretKey
        Defines the API secret key

        By default the value defined by Add-DattoRMMAPIKey is used

    .PARAMETER Force
        Requests a new access token even if the cached token is still valid

    .EXAMPLE
        Request-DattoRMMAccessToken

        Returns the cached access token or requests a new access token with the keys
        defined by Add-DattoRMMAPIKey

    .EXAMPLE
        Request-DattoRMMAccessToken -Force

        Requests a new access token

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Request-DattoRMMAccessToken.html
#>

    [CmdletBinding(DefaultParameterSetName = 'RequestToken')]
    [Alias('Set-DattoRMMAccessToken')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [Alias('ApiUri')]
        [string]$BaseUri = $DattoRMMModuleBaseUri,

        [Parameter(Mandatory = $false)]
        [string]$ApiKey,

        [Parameter(Mandatory = $false)]
        [string]$ApiSecretKey,

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    begin {}

    process {

        if (-not $BaseUri) { throw "The base URI is not set. Run Add-DattoRMMBaseURI to set the base URI" }
        $BaseUri = $BaseUri.TrimEnd('/')

        $UseModuleKeys  = -not $ApiKey -and -not $ApiSecretKey
        $Cached         = $DattoRMMModuleAccessToken

        if (-not $Force -and $UseModuleKeys -and $Cached -and $Cached.access_token -and $Cached.BaseUri -eq $BaseUri -and $Cached.ExpiresOn -gt [datetime]::UtcNow.AddMinutes(5)) {
            Write-Verbose "Using the cached access token that expires on [ $($Cached.ExpiresOn.ToString('u')) ]"
            return $Cached
        }

        if ($UseModuleKeys) {
            $Keys           = Get-DattoRMMAPIKey -AsPlainText -WarningAction SilentlyContinue
            $ApiKey         = $Keys.ApiKey
            $ApiSecretKey   = $Keys.ApiSecretKey
            $Keys           = $null
        }

        if (-not $ApiKey -or -not $ApiSecretKey) { throw "The API keys are not set. Run Add-DattoRMMAPIKey to set the API keys" }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        # Datto RMM uses the password grant of the public client (public-client:public) to exchange the API keys for a token
        $ClientCredential = [Convert]::ToBase64String( [System.Text.Encoding]::ASCII.GetBytes('public-client:public') )

        $InvokeParams = @{
            Method          = 'POST'
            Uri             = "$BaseUri/auth/oauth/token"
            Headers         = @{ 'Authorization' = "Basic $ClientCredential"; 'Accept' = 'application/json' }
            ContentType     = 'application/x-www-form-urlencoded'
            Body            = 'grant_type=password&username={0}&password={1}' -f [System.Uri]::EscapeDataString($ApiKey), [System.Uri]::EscapeDataString($ApiSecretKey)
            UserAgent       = $DattoRMMModuleUserAgent
            UseBasicParsing = $true
            ErrorAction     = 'Stop'
        }

        Write-Verbose "Requesting an access token from [ $($InvokeParams.Uri) ]"

        try {
            $Response = Invoke-RestMethod @InvokeParams
        }
        catch {
            $StatusCode = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { $null }
            throw "Request-DattoRMMAccessToken : [ $StatusCode ] Unable to request an access token from [ $($InvokeParams.Uri) ], verify the base URI & API keys - $($_.Exception.Message)"
        }
        finally {
            $InvokeParams   = $null
            $ApiSecretKey   = $null
        }

        if (-not $Response.access_token) { throw "Request-DattoRMMAccessToken : The response did not contain an access token" }

        $ExpiresIn = if ($Response.expires_in) { [int64]$Response.expires_in } else { 3600 }

        $Token = [PSCustomObject]@{
            access_token    = $Response.access_token
            token_type      = $Response.token_type
            expires_in      = $ExpiresIn
            scope           = $Response.scope
            ExpiresOn       = [datetime]::UtcNow.AddSeconds($ExpiresIn)
            BaseUri         = $BaseUri
        }

        if ($UseModuleKeys) {
            Set-Variable -Name 'DattoRMMModuleAccessToken' -Value $Token -Option ReadOnly -Scope Global -Force
        }

        return $Token

    }

    end {}

}
