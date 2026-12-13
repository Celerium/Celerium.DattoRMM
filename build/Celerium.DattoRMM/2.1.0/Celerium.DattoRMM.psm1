#Region '.\Private\ApiCalls\ConvertTo-DattoRMMQueryString.ps1' -1

function ConvertTo-DattoRMMQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-DattoRMMQueryString cmdlet converts & formats a hashtable
        of parameters into a url encoded query string that is later appended to
        the resource uri of an API call

        This is an internal helper function that is used by Invoke-DattoRMMRequest

        Conversion rules:
            - $null values are skipped
            - Arrays are sent as comma separated lists
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ssZ
            - Booleans are sent as lowercase true\false
            - Hashtables & objects are sent as compressed JSON

    .PARAMETER UriFilter
        Hashtable of query string parameters

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .EXAMPLE
        ConvertTo-DattoRMMQueryString -UriFilter @{ limit = 10; ids = 1,2,3 }

        Returns 'ids=1,2,3&limit=10'

    .EXAMPLE
        ConvertTo-DattoRMMQueryString -UriFilter @{ states = 'active','expired' } -MultiValueParameter 'states'

        Returns 'states=active&states=expired'

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/ConvertTo-DattoRMMQueryString.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$UriFilter,

        [Parameter(Mandatory = $false)]
        [string[]]$MultiValueParameter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }

            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            if ($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
                return (ConvertTo-Json -InputObject $Value -Compress -Depth 10)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Pairs = foreach ($Key in ($UriFilter.Keys | Sort-Object)) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            $EncodedKey = [System.Uri]::EscapeDataString($Key)

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {

                $Items = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { [System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $_) ) })
                if ($Items.Count -eq 0) { continue }

                if ($MultiValueParameter -contains $Key) { foreach ($Item in $Items) { "$EncodedKey=$Item" } }
                else { "$EncodedKey=$($Items -join ',')" }

            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return ($Pairs -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-DattoRMMQueryString.ps1' 106
#Region '.\Private\ApiCalls\Get-DattoRMMUriParameter.ps1' -1

function Get-DattoRMMUriParameter {
<#
    .SYNOPSIS
        Gets the query string parameters from a public function

    .DESCRIPTION
        The Get-DattoRMMUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as query string parameters

        PowerShell common parameters, module parameters (AllResults, Raw, & OutFile), and any
        parameter used elsewhere in the request (path, header, & body parameters) are removed

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Exclude
        Names of parameters that are not query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to the API parameter name

        Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (Filter = filter)

        Switch parameters are converted to booleans

    .EXAMPLE
        Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

        Returns a hashtable of all bound parameters except common parameters & DeviceUid

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'AllResults', 'Raw', 'OutFile'
        ) + $Exclude

    }

    process {

        $UriFilter = @{}

        foreach ($Key in $BoundParameter.Keys) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] } else { $Key.Substring(0,1).ToLowerInvariant() + $Key.Substring(1) }
            # Switch parameters (such as -Muted) are sent as true\false
            $Value = $BoundParameter[$Key]
            if ($Value -is [System.Management.Automation.SwitchParameter]) { $Value = $Value.IsPresent }

            $UriFilter[$ApiName] = $Value

        }

        return $UriFilter

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-DattoRMMUriParameter.ps1' 87
#Region '.\Private\ApiCalls\Invoke-DattoRMMRequest.ps1' -1

function Invoke-DattoRMMRequest {
<#
    .SYNOPSIS
        Makes an API request to the Datto RMM API

    .DESCRIPTION
        The Invoke-DattoRMMRequest cmdlet invokes an API request to the Datto RMM API

        This is an internal function that is used by all public functions

        Every request uses an OAuth bearer token. The token is requested with the API keys
        (Request-DattoRMMAccessToken), cached, & requested again shortly before it expires. When a
        GET request is rejected with a 401 status code a new token is requested & the request is
        sent once more

        GET requests are read-only. Any request that is not a GET request is a write request.
        Write requests are never retried

        By default only the data of a response is returned, such as the sites of a paged response.
        Use -Raw to return the full response (pageDetails & data)

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call, such as /v2/account

        The path is appended to the base URI & API path defined by Add-DattoRMMBaseURI

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri

        Arrays are sent as comma separated lists, dates are converted to UTC,
        and booleans are sent as lowercase true\false values

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .PARAMETER Headers
        Hashtable of additional request headers

        The Authorization header cannot be overwritten

    .PARAMETER Data
        Optional object to send as the JSON request body

        A string is sent as is and must already be JSON, any other object is converted to JSON

    .PARAMETER AllResults
        Returns all items from an endpoint by following the nextPageUrl of every page

        Ignored for write requests

    .PARAMETER Raw
        Returns the full API response object (pageDetails & data) instead of only the data

    .EXAMPLE
        Invoke-DattoRMMRequest -Method GET -ResourceURI '/v2/account/sites' -UriFilter @{ max = 10 }

        Invoke a rest method against the defined resource using the provided query parameters

    .EXAMPLE
        Invoke-DattoRMMRequest -ResourceURI '/v2/account/devices' -AllResults

        Returns every device by requesting every page of the results

    .EXAMPLE
        Invoke-DattoRMMRequest -Method PUT -ResourceURI '/v2/account/variable' -Data @{ name = 'Example'; value = '1' } -WhatIf

        Shows the write request without sending it

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Invoke-DattoRMMRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        [string[]]$MultiValueParameter,

        [Parameter()]
        [hashtable]$Headers,

        [Parameter()]
        $Data,

        [Parameter()]
        [switch]$AllResults,

        [Parameter()]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $PageResults    = $AllResults -and -not $IsWrite

        $BaseUri    = Get-DattoRMMBaseURI -WarningAction SilentlyContinue
        $ApiUri     = Get-DattoRMMBaseURI -AndApiUri -WarningAction SilentlyContinue
        $ApiKey     = Get-DattoRMMAPIKey -WarningAction SilentlyContinue
        if (-not $BaseUri -or -not $ApiKey) {
            throw "No authentication method or base uri found, please run Add-DattoRMMAPIKey & Add-DattoRMMBaseURI to continue"
        }
        $ApiKey = $null

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $ApiHost = ([System.Uri]$BaseUri).Authority

        $ResourceURI = '/' + $ResourceURI.TrimStart('/')

        function Get-ResponseDataName {
            # Paged responses return the data (sites, devices, alerts, etc.) next to the pageDetails property
            param ($Response)

            if ($Response -isnot [System.Management.Automation.PSCustomObject]) { return $null }

            $Names = @($Response.PSObject.Properties.Name)
            if ($Names -notcontains 'pageDetails') { return $null }

            $Candidates = @($Names | Where-Object { $_ -notin 'pageDetails', 'error' })
            $ArrayName  = $Candidates | Where-Object { $Response.$_ -is [System.Array] } | Select-Object -First 1
            if ($ArrayName) { return $ArrayName }

            return ($Candidates | Select-Object -First 1)
        }

        function Get-RequestHeader {
            param ([switch]$Force)

            $Token = Request-DattoRMMAccessToken -Force:$Force -ErrorAction Stop

            $RequestHeaders = @{}
            foreach ($Key in $Headers.Keys) { $RequestHeaders[$Key] = $Headers[$Key] }
            $RequestHeaders['Authorization']    = "Bearer $($Token.access_token)"
            $RequestHeaders['Accept']           = 'application/json'

            return $RequestHeaders
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $AllResponseData    = [System.Collections.Generic.List[object]]::new()
        $LastResponse       = $null
        $DataName           = $null
        $MorePages          = $false
        $PageCount          = 0
        $TokenRefreshed     = $false

        $RequestHeaders     = Get-RequestHeader

        $QueryString    = ConvertTo-DattoRMMQueryString -UriFilter $UriFilter -MultiValueParameter $MultiValueParameter
        $TargetUri      = $ApiUri + $ResourceURI
        if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

        $Body = $null
        if ($PSBoundParameters.ContainsKey('Data') -and $null -ne $Data) {
            $Json = if ($Data -is [string]) { $Data } else { ConvertTo-Json -InputObject $Data -Depth $DattoRMMModuleJSONConversionDepth -Compress }
            # Sent as UTF-8 bytes, Windows PowerShell would otherwise encode a string body as ISO-8859-1
            $Body = [System.Text.Encoding]::UTF8.GetBytes($Json)
        }

        do {

            $PageCount++

            $InvokeParams = @{
                Method          = $Method
                Uri             = $TargetUri
                Headers         = $RequestHeaders
                UserAgent       = $DattoRMMModuleUserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            if ($IsWrite) { $InvokeParams.ContentType = 'application/json; charset=utf-8' }
            if ($null -ne $Body) { $InvokeParams.Body = $Body }

            # Keeps the access token out of the debug variable
            $DebugParams = @{} + $InvokeParams
            $DebugParams.Headers = @{} + $RequestHeaders
            $DebugParams.Headers['Authorization'] = 'Bearer *******'
            if ($null -ne $Body) { $DebugParams.Body = $Json }
            Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            $RetryCount     = 0
            $RetryMax       = 3
            $WebResponse    = $null

            while ($null -eq $WebResponse) {

                try {
                    $WebResponse = Invoke-WebRequest @InvokeParams
                }
                catch {

                    $ErrorRecord    = $_
                    $StatusCode     = $null
                    $RetryAfter     = $null

                    if ($ErrorRecord.Exception.Response) {
                        $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                        try {
                            $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                            if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                                if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                            }
                            elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                        }
                        catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                    }

                    # Prefer the error detail returned by the API
                    $Detail = $ErrorRecord.Exception.Message
                    if ($ErrorRecord.ErrorDetails.Message) {
                        try {
                            $ApiError = $ErrorRecord.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                            if ($ApiError.message)              { $Detail = "$($ApiError.message)" }
                            elseif ($ApiError.error_description){ $Detail = "$($ApiError.error_description)" }
                            elseif ($ApiError.error)            { $Detail = "$($ApiError.error)" }
                            else                                { $Detail = $ErrorRecord.ErrorDetails.Message }
                        }
                        catch { $Detail = $ErrorRecord.ErrorDetails.Message }
                    }

                    # An expired or revoked token is replaced once, only for read requests
                    if ($StatusCode -eq 401 -and -not $IsWrite -and -not $TokenRefreshed) {
                        Write-Verbose "[ $FunctionName ] - The access token was rejected, requesting a new access token"
                        $TokenRefreshed         = $true
                        $RequestHeaders         = Get-RequestHeader -Force
                        $InvokeParams.Headers   = $RequestHeaders
                        continue
                    }

                    # A write request is never sent again because it could be applied twice
                    $Retryable = (-not $IsWrite) -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 ) )

                    if (-not $Retryable) {
                        Write-Warning 'The [ Invoke_DattoRMMRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                        switch ($StatusCode) {
                            401     { throw "Invoke-DattoRMMRequest : [ 401 ] Unauthorized, verify the API keys - [ $ResourceURI ]" }
                            403     { throw "Invoke-DattoRMMRequest : [ 403 ] Forbidden, the API user is not allowed to access this resource or the IP address was blocked for exceeding the rate limit - [ $ResourceURI ]" }
                            404     { throw "Invoke-DattoRMMRequest : [ 404 ] URI not found - [ $ResourceURI ]" }
                            default { throw "Invoke-DattoRMMRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                        }
                    }

                    $RetryCount++
                    if ($RetryCount -ge $RetryMax) {
                        throw "Invoke-DattoRMMRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                    }

                    $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                    if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                    Write-Warning "Invoke-DattoRMMRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                    Start-Sleep -Seconds $WaitTime

                }

            }

            $Bytes          = $WebResponse.RawContentStream.ToArray()
            $ContentType    = "$($WebResponse.Headers['Content-Type'])"

            # Windows PowerShell decodes responses without a charset as ISO-8859-1
            $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

            $Response = $null
            if ($ContentType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') {

                if ($Content.Trim()) {
                    try { $Response = $Content | ConvertFrom-Json -ErrorAction Stop }
                    catch {
                        # An object with property names that only differ by case (OID & oid) can only be read as a hashtable
                        if ($PSVersionTable.PSVersion.Major -ge 7) { $Response = $Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop }
                        else { throw "Invoke-DattoRMMRequest : Unable to read the response of [ $ResourceURI ] - $($_.Exception.Message)" }
                    }
                }

                # An array with zero or one item is not returned as an array when it is converted from JSON
                if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }

            }
            elseif ($Content.Trim()) { $Response = $Content }

            if ($null -eq $Response) { $Response = [PSCustomObject]@{} }

            $LastResponse   = $Response
            $MorePages      = $false
            $DataName       = Get-ResponseDataName -Response $Response

            if ($PageResults -and $DataName) {

                Write-Verbose "[ $FunctionName ] - Processing page [ $PageCount ] with [ $($Response.pageDetails.count) ] items"

                foreach ($Item in @($Response.$DataName)) { if ($null -ne $Item) { $AllResponseData.Add($Item) } }

                $NextPageUrl = "$($Response.pageDetails.nextPageUrl)"
                if ($NextPageUrl -and $NextPageUrl -ne $TargetUri -and $PageCount -lt 10000) {

                    $NextUri = $null
                    if (-not [System.Uri]::TryCreate($NextPageUrl, [System.UriKind]::Absolute, [ref]$NextUri)) { $NextUri = [System.Uri]::new([System.Uri]$ApiUri, $NextPageUrl) }

                    # The access token is only ever sent to the Datto RMM API host
                    if ($NextUri.Authority -ne $ApiHost -or $NextUri.Scheme -ne 'https') {
                        throw "Invoke-DattoRMMRequest : The next page url [ $($NextUri.GetLeftPart([System.UriPartial]::Authority)) ] is not the Datto RMM API host [ $ApiHost ] - [ $ResourceURI ]"
                    }

                    $TargetUri = $NextUri.AbsoluteUri
                    $MorePages = $true

                }

            }

        } while ($MorePages)

        $WasPaged = $PageResults -and $DataName

        if ($WasPaged -and $Raw) {
            return [PSCustomObject]@{
                pageDetails = [PSCustomObject]@{
                    count       = $AllResponseData.Count
                    totalCount  = $LastResponse.pageDetails.totalCount
                    prevPageUrl = $null
                    nextPageUrl = $null
                }
                $DataName   = $AllResponseData.ToArray()
            }
        }
        if ($WasPaged)  { return $AllResponseData.ToArray() }
        if ($Raw)       { return $LastResponse }

        if ($DataName)  { return $LastResponse.$DataName }

        return $LastResponse

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-DattoRMMRequest.ps1' 373
#Region '.\Private\ApiKeys\Add-DattoRMMAPIKey.ps1' -1

function Add-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Sets the API key & secret key used to authenticate all API calls

    .DESCRIPTION
        The Add-DattoRMMAPIKey cmdlet sets the API key & secret key which are used to request the
        OAuth access token that authenticates all API calls made to the Datto RMM API

        The API key is stored in memory as plain text & the secret key is stored in memory
        as a SecureString

        Datto RMM API keys are created for an API user in the Datto RMM web portal
            Setup > Users > (user) > API Keys

        Any cached access token is removed so that the next API call requests a new access
        token with the new keys

    .PARAMETER ApiKey
        Defines your API key

    .PARAMETER ApiSecretKey
        Defines your API secret key as plain text

        If neither ApiSecretKey nor ApiSecretKeySecureString is defined the cmdlet will prompt
        you to enter the secret key which will be stored as a SecureString

    .PARAMETER ApiSecretKeySecureString
        Input a SecureString object containing the API secret key

    .EXAMPLE
        Add-DattoRMMAPIKey -ApiKey '12345'

        Uses '12345' as the API key & prompts to enter in the secret key which
        will be stored as a SecureString

    .EXAMPLE
        Add-DattoRMMAPIKey -ApiKey '12345' -ApiSecretKey '123456789'

        Converts the secret key to a SecureString and stores both keys in global variables

    .EXAMPLE
        '123456789' | Add-DattoRMMAPIKey -ApiKey '12345'

        The secret key is passed in from the pipeline

    .EXAMPLE
        Add-DattoRMMAPIKey -ApiKey '12345' -ApiSecretKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the secret key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-DattoRMMAPIKey')]
    Param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$ApiKey,

        [Parameter(Mandatory = $false, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiSecretKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [Alias('ApiKeySecureString')]
        [securestring]$ApiSecretKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiSecretKey) {
                    $SecureString = ConvertTo-SecureString $ApiSecretKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API secret key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiSecretKeySecureString }

        }

        Set-Variable -Name 'DattoRMMModuleApiKey'           -Value $ApiKey          -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoRMMModuleApiSecretKey'     -Value $SecureString    -Option ReadOnly -Scope Global -Force

        # A token of other keys must not be used
        Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Add-DattoRMMAPIKey.ps1' 106
#Region '.\Private\ApiKeys\Get-DattoRMMAccessToken.ps1' -1

function Get-DattoRMMAccessToken {
<#
    .SYNOPSIS
        Gets the cached Datto RMM access token

    .DESCRIPTION
        The Get-DattoRMMAccessToken cmdlet gets the cached OAuth access token from the
        DattoRMMModuleAccessToken global variable

        The token is requested automatically by the first API call, use Request-DattoRMMAccessToken
        to request a token manually

    .EXAMPLE
        Get-DattoRMMAccessToken

        Returns the cached access token & the time (UTC) it expires

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAccessToken.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoRMMModuleAccessToken.access_token) { $DattoRMMModuleAccessToken }
        else { Write-Warning "The Datto RMM access token is not set. The token is requested by the first API call or with Request-DattoRMMAccessToken" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-DattoRMMAccessToken.ps1' 40
#Region '.\Private\ApiKeys\Get-DattoRMMAPIKey.ps1' -1

function Get-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Gets the Datto RMM API key & secret key

    .DESCRIPTION
        The Get-DattoRMMAPIKey cmdlet gets the Datto RMM API key & secret key from
        the global variables and returns them as an object

        By default the secret key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API secret key in plain text

    .EXAMPLE
        Get-DattoRMMAPIKey

        Gets the API key & secret key and returns them as an object with the
        secret key as a SecureString

    .EXAMPLE
        Get-DattoRMMAPIKey -AsPlainText

        Gets the API key & secret key and returns them as an object with the
        secret key as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($DattoRMMModuleApiKey -and $DattoRMMModuleApiSecretKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($DattoRMMModuleApiSecretKey)
                    [PSCustomObject]@{
                        ApiKey          = $DattoRMMModuleApiKey
                        ApiSecretKey    = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                    }
                }
                else {
                    [PSCustomObject]@{
                        ApiKey          = $DattoRMMModuleApiKey
                        ApiSecretKey    = $DattoRMMModuleApiSecretKey
                    }
                }

            }
            else { Write-Warning "The Datto RMM API keys are not set. Run Add-DattoRMMAPIKey to set the API keys" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-DattoRMMAPIKey.ps1' 78
#Region '.\Private\ApiKeys\Remove-DattoRMMAPIKey.ps1' -1

function Remove-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Removes the API key, secret key, & access token from the global variables

    .DESCRIPTION
        The Remove-DattoRMMAPIKey cmdlet removes the API key, secret key, & the cached
        access token from the global variables

    .EXAMPLE
        Remove-DattoRMMAPIKey

        Removes the API key, secret key, & access token from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Remove-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoRMMModuleApiKey -or [bool]$DattoRMMModuleApiSecretKey -or [bool]$DattoRMMModuleAccessToken) {
            if ($PSCmdlet.ShouldProcess('DattoRMMModuleApiKey, DattoRMMModuleApiSecretKey, DattoRMMModuleAccessToken')) {
                Remove-Variable -Name 'DattoRMMModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoRMMModuleApiSecretKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Datto RMM API keys are not set. Nothing to remove" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-DattoRMMAPIKey.ps1' 43
#Region '.\Private\ApiKeys\Request-DattoRMMAccessToken.ps1' -1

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
#EndRegion '.\Private\ApiKeys\Request-DattoRMMAccessToken.ps1' 152
#Region '.\Private\ApiKeys\Test-DattoRMMAPIKey.ps1' -1

function Test-DattoRMMAPIKey {
<#
    .SYNOPSIS
        Test the Datto RMM API keys

    .DESCRIPTION
        The Test-DattoRMMAPIKey cmdlet tests the base URI & API keys that
        are defined by the Add-DattoRMMBaseURI & Add-DattoRMMAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test requests a new access token & makes a single GET request to
        the /v2/account endpoint

        A 200 status code means the base URI & API keys are valid. A 401 status code means
        the API keys were not accepted

    .PARAMETER BaseUri
        Define the base URI for the Datto RMM API connection
        using Datto's URI or a custom URI

        By default the value used is the one defined by the
        Add-DattoRMMBaseURI function

    .EXAMPLE
        Test-DattoRMMAPIKey

        Tests the base URI & API keys that are defined by the
        Add-DattoRMMBaseURI & Add-DattoRMMAPIKey cmdlets

    .EXAMPLE
        Test-DattoRMMAPIKey -BaseUri https://zinfandel-api.centrastage.net

        Tests the defined base URI & the API keys that were defined by
        the Add-DattoRMMAPIKey cmdlet

        The full test uri in this example is:
            https://zinfandel-api.centrastage.net/api/v2/account

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Test-DattoRMMAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $DattoRMMModuleBaseUri
    )

    begin { $ResourceUri = '/v2/account' }

    process {

        $ApiKey = Get-DattoRMMAPIKey -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API keys are not set. Please run the Add-DattoRMMAPIKey & Add-DattoRMMBaseURI cmdlets before running this function"
            return
        }

        $BaseUri    = $BaseUri.TrimEnd('/')
        $ApiPath    = if ($DattoRMMModuleBaseApiUri) { $DattoRMMModuleBaseApiUri } else { '/api' }
        $TargetUri  = $BaseUri + $ApiPath + $ResourceUri
        Write-Verbose "Testing API keys against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Token = Request-DattoRMMAccessToken -BaseUri $BaseUri -Force -ErrorAction Stop

            $Headers = @{
                'Authorization' = "Bearer $($Token.access_token)"
                'Accept'        = 'application/json'
            }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $DattoRMMModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            $StatusCode = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode }
                          elseif ($_.Exception.Message -match '\[ (\d{3}) \]') { [int]$Matches[1] }
                          else { $null }

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = $StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $Token      = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-DattoRMMAPIKey.ps1' 135
#Region '.\Private\BaseUri\Add-DattoRMMBaseURI.ps1' -1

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
#EndRegion '.\Private\BaseUri\Add-DattoRMMBaseURI.ps1' 121
#Region '.\Private\BaseUri\Get-DattoRMMBaseURI.ps1' -1

function Get-DattoRMMBaseURI {
<#
    .SYNOPSIS
        Shows the Datto RMM base URI

    .DESCRIPTION
        The Get-DattoRMMBaseURI cmdlet shows the Datto RMM base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the API path (/api)

    .EXAMPLE
        Get-DattoRMMBaseURI

        Shows the Datto RMM base URI value defined in the global variable

    .EXAMPLE
        Get-DattoRMMBaseURI -AndApiUri

        Shows the Datto RMM base URI value with the API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$DattoRMMModuleBaseUri) {
            if ($AndApiUri) { $DattoRMMModuleBaseUri + $DattoRMMModuleBaseApiUri }
            else { $DattoRMMModuleBaseUri }
        }
        else { Write-Warning "The Datto RMM base URI is not set. Run Add-DattoRMMBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-DattoRMMBaseURI.ps1' 51
#Region '.\Private\BaseUri\Remove-DattoRMMBaseURI.ps1' -1

function Remove-DattoRMMBaseURI {
<#
    .SYNOPSIS
        Removes the Datto RMM base URI global variable

    .DESCRIPTION
        The Remove-DattoRMMBaseURI cmdlet removes the Datto RMM base URI, the API path,
        & the cached access token from the global variables

    .EXAMPLE
        Remove-DattoRMMBaseURI

        Removes the Datto RMM base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Remove-DattoRMMBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$DattoRMMModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('DattoRMMModuleBaseUri')) {
                    Remove-Variable -Name 'DattoRMMModuleBaseUri' -Scope Global -Force
                    Remove-Variable -Name 'DattoRMMModuleBaseApiUri' -Scope Global -Force -ErrorAction SilentlyContinue
                    Remove-Variable -Name 'DattoRMMModuleAccessToken' -Scope Global -Force -ErrorAction SilentlyContinue
                }
            }
            $false  { Write-Warning "The Datto RMM base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-DattoRMMBaseURI.ps1' 47
#Region '.\Private\ModuleSettings\Export-DattoRMMModuleSettings.ps1' -1

function Export-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Exports the DattoRMM BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-DattoRMMModuleSettings cmdlet exports the DattoRMM BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTORMM_BASE_URI,
        DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables or a secret store instead

    .PARAMETER DattoRMMConfigPath
        Define the location to store the DattoRMM configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigFile
        Define the name of the DattoRMM configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-DattoRMMModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoRMM configuration file located at:
            $env:USERPROFILE\Celerium.DattoRMM\config.psd1

    .EXAMPLE
        Export-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoRMM configuration file located at:
            C:\Celerium.DattoRMM\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Export-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [Alias('DattoRMMConfFile')]
        [string]$DattoRMMConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables or a more secure & cross-platform storage method"
        }

        $DattoRMMConfig = Join-Path -Path $DattoRMMConfigPath -ChildPath $DattoRMMConfigFile

        $GlobalModuleVariables = @('DattoRMMModuleBaseUri', 'DattoRMMModuleBaseApiUri', 'DattoRMMModuleApiKey', 'DattoRMMModuleApiSecretKey', 'DattoRMMModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export DattoRMM Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $DattoRMMModuleApiSecretKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $DattoRMMConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $DattoRMMConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    DattoRMMModuleBaseUri             = '$($DattoRMMModuleBaseUri -replace "'","''")'
    DattoRMMModuleBaseApiUri     = '$($DattoRMMModuleBaseApiUri -replace "'","''")'
    DattoRMMModuleApiKey              = '$($DattoRMMModuleApiKey -replace "'","''")'
    DattoRMMModuleApiSecretKey        = '$SecureString'
    DattoRMMModuleJSONConversionDepth = '$DattoRMMModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $DattoRMMConfig -Force

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-DattoRMMModuleSettings.ps1' 107
#Region '.\Private\ModuleSettings\Get-DattoRMMModuleSettings.ps1' -1

function Get-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Gets the saved DattoRMM configuration settings

    .DESCRIPTION
        The Get-DattoRMMModuleSettings cmdlet gets the saved DattoRMM configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigPath
        Define the location to store the DattoRMM configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigFile
        Define the name of the DattoRMM configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the DattoRMM configuration file

    .EXAMPLE
        Get-DattoRMMModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-DattoRMMModuleSettings

        The default location of the DattoRMM configuration file is:
            $env:USERPROFILE\Celerium.DattoRMM\config.psd1

    .EXAMPLE
        Get-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the DattoRMM configuration file in this example is:
            C:\Celerium.DattoRMM\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [Alias('DattoRMMConfFile')]
        [string]$DattoRMMConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $DattoRMMConfig = Join-Path -Path $DattoRMMConfigPath -ChildPath $DattoRMMConfigFile
    }

    process {

        if (Test-Path -Path $DattoRMMConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $DattoRMMConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $DattoRMMConfigPath -Filename $DattoRMMConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $DattoRMMConfig ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-DattoRMMModuleSettings.ps1' 92
#Region '.\Private\ModuleSettings\Import-DattoRMMModuleSettings.ps1' -1

function Import-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Imports the DattoRMM BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-DattoRMMModuleSettings cmdlet imports the DattoRMM BaseURI, API, & JSON configuration
        information stored in the DattoRMM configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

        The DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER DattoRMMConfigPath
        Define the location to store the DattoRMM configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigFile
        Define the name of the DattoRMM configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER SkipRequestToken
        Kept for compatibility with 1.x, no access token is requested when the settings are imported

        The access token is requested by the first API call

    .EXAMPLE
        Import-DattoRMMModuleSettings

        Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the DattoRMM configuration file is:
            $env:USERPROFILE\Celerium.DattoRMM\config.psd1

    .EXAMPLE
        Import-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the DattoRMM configuration file in this example is:
            C:\Celerium.DattoRMM\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Import-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [Alias('DattoRMMConfFile')]
        [string]$DattoRMMConfigFile = 'config.psd1',

        [Parameter()]
        [switch]$SkipRequestToken
    )

    begin {

        $DattoRMMConfig = Join-Path -Path $DattoRMMConfigPath -ChildPath $DattoRMMConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.DattoRMM/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        # The access token is requested by the first API call, no request is made when the module is imported
        if ($SkipRequestToken) { Write-Verbose 'The access token is requested by the first API call, -SkipRequestToken is no longer needed' }

        Set-Variable -Name "DattoRMMModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "DattoRMMModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $DattoRMMConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $DattoRMMConfig -ErrorAction Stop

                # A 1.x configuration file stores the API path with the version (/api/v2), Add-DattoRMMBaseURI removes the version
                if ($TempConfig.DattoRMMModuleBaseUri) {
                    $BaseApiUri = if ($null -ne $TempConfig.DattoRMMModuleBaseApiUri) { "$($TempConfig.DattoRMMModuleBaseApiUri)" } else { '/api' }
                    Add-DattoRMMBaseURI -BaseUri $TempConfig.DattoRMMModuleBaseUri -BaseApiUri $BaseApiUri
                }

                if ($TempConfig.DattoRMMModuleJSONConversionDepth) {
                    Set-Variable -Name "DattoRMMModuleJSONConversionDepth" -Value ([int]$TempConfig.DattoRMMModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.DattoRMMModuleApiKey) {
                    Set-Variable -Name "DattoRMMModuleApiKey"        -Value $TempConfig.DattoRMMModuleApiKey -Option ReadOnly -Scope Global -Force
                }

                if ($TempConfig.DattoRMMModuleApiSecretKey) {
                    $SecretKey = ConvertTo-SecureString $TempConfig.DattoRMMModuleApiSecretKey
                    Set-Variable -Name "DattoRMMModuleApiSecretKey"  -Value $SecretKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.DattoRMM Module configuration loaded successfully from [ $DattoRMMConfig ]"
            }
            catch {
                Write-Warning "The Celerium.DattoRMM Module configuration at [ $DattoRMMConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $DattoRMMConfig ] run Add-DattoRMMAPIKey & Add-DattoRMMBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:DATTORMM_BASE_URI) {
            try { Add-DattoRMMBaseURI -BaseUri $env:DATTORMM_BASE_URI }
            catch { Write-Warning "The DATTORMM_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:DATTORMM_API_KEY -and $env:DATTORMM_API_SECRET_KEY) {
            Add-DattoRMMAPIKey -ApiKey $env:DATTORMM_API_KEY -ApiSecretKey $env:DATTORMM_API_SECRET_KEY
        }
        elseif ($env:DATTORMM_API_KEY -or $env:DATTORMM_API_SECRET_KEY) {
            Write-Warning 'Both the DATTORMM_API_KEY & DATTORMM_API_SECRET_KEY environment variables must be set, the API keys were not loaded from the environment'
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-DattoRMMModuleSettings.ps1' 150
#Region '.\Private\ModuleSettings\Initialize-DattoRMMModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-DattoRMMModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-DattoRMMModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-DattoRMMModuleSettings.ps1' -1

function Remove-DattoRMMModuleSettings {
<#
    .SYNOPSIS
        Removes the stored DattoRMM configuration folder

    .DESCRIPTION
        The Remove-DattoRMMModuleSettings cmdlet removes the DattoRMM folder and its files
        This cmdlet also has the option to remove sensitive DattoRMM variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER DattoRMMConfigPath
        Define the location of the DattoRMM configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.DattoRMM

    .PARAMETER AndVariables
        Define if sensitive DattoRMM variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-DattoRMMModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the DattoRMM configuration folder is:
            $env:USERPROFILE\Celerium.DattoRMM

    .EXAMPLE
        Remove-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive DattoRMM variables exist then they are removed as well

        The location of the DattoRMM configuration folder in this example is:
            C:\Celerium.DattoRMM

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Internal/Remove-DattoRMMModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [Alias('DattoRMMConfPath')]
        [string]$DattoRMMConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $DattoRMMConfigPath)  {

            Remove-Item -Path $DattoRMMConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            If ($AndVariables) {
                Remove-DattoRMMAPIKey
                Remove-DattoRMMBaseURI
            }

            if ($WhatIfPreference -eq $false) {

                if (!(Test-Path $DattoRMMConfigPath)) {
                    Write-Output "The Celerium.DattoRMM configuration folder has been removed successfully from [ $DattoRMMConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.DattoRMM configuration folder could not be removed from [ $DattoRMMConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $DattoRMMConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-DattoRMMModuleSettings.ps1' 92
#Region '.\Public\Account\Get-DattoRMMAccount.ps1' -1

function Get-DattoRMMAccount {
<#
    .SYNOPSIS
        Fetches the authenticated user's account data

    .DESCRIPTION
        The Get-DattoRMMAccount cmdlet invokes the GET method of the /v2/account endpoint (Fetches the authenticated user's account data)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccount

        Returns the result of the /v2/account endpoint

    .NOTES
        Endpoint : GET /v2/account

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccount.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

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
#EndRegion '.\Public\Account\Get-DattoRMMAccount.ps1' 60
#Region '.\Public\Account\Get-DattoRMMAccountAlert.ps1' -1

function Get-DattoRMMAccountAlert {
<#
    .SYNOPSIS
        Fetches open alerts of the authenticated user's account / Fetches resolved alerts of the authenticated user's account

    .DESCRIPTION
        -AlertType Open - The Get-DattoRMMAccountAlert cmdlet invokes the GET method of the /v2/account/alerts/open endpoint (Fetches open alerts of the authenticated user's account)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

        -AlertType Resolved - The Get-DattoRMMAccountAlert cmdlet invokes the GET method of the /v2/account/alerts/resolved endpoint (Fetches resolved alerts of the authenticated user's account)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Muted
        Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

    .PARAMETER AlertType
        Defines which alerts are returned

        Open = GET /v2/account/alerts/open
        Resolved = GET /v2/account/alerts/resolved
        All = every endpoint above, the results are returned one after the other

        Default value: Open

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountAlert

        Returns the result of the /v2/account/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMAccountAlert -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMAccountAlert -AllResults

        Returns every item from the /v2/account/alerts/open endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMAccountAlert -AlertType Resolved

        Returns the result of the /v2/account/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMAccountAlert -AlertType Resolved -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMAccountAlert -AlertType Resolved -AllResults

        Returns every item from the /v2/account/alerts/resolved endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMAccountAlert -AlertType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/account/alerts/open
        Endpoint : GET /v2/account/alerts/resolved

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$Muted,

        [Parameter(Mandatory = $false)]
        [ValidateSet('All', 'Open', 'Resolved')]
        [string]$AlertType = 'Open',

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUris = switch ($AlertType) {
            'All' { "/v2/account/alerts/open", "/v2/account/alerts/resolved" }
            'Open' { "/v2/account/alerts/open" }
            'Resolved' { "/v2/account/alerts/resolved" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertType'

        foreach ($ResourceUri in $ResourceUris) {

            $InvokeParams = @{
                Method      = 'GET'
                ResourceURI = $ResourceUri
                UriFilter   = $UriParameters
                AllResults  = $AllResults
                Raw         = $Raw
            }

            Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            Invoke-DattoRMMRequest @InvokeParams

        }

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountAlert.ps1' 145
#Region '.\Public\Account\Get-DattoRMMAccountComponent.ps1' -1

function Get-DattoRMMAccountComponent {
<#
    .SYNOPSIS
        Fetches the components records of the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountComponent cmdlet invokes the GET method of the /v2/account/components endpoint (Fetches the components records of the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountComponent

        Returns the result of the /v2/account/components endpoint

    .EXAMPLE
        Get-DattoRMMAccountComponent -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/components endpoint

    .EXAMPLE
        Get-DattoRMMAccountComponent -AllResults

        Returns every item from the /v2/account/components endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/components

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountComponent.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/components"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountComponent.ps1' 91
#Region '.\Public\Account\Get-DattoRMMAccountDevice.ps1' -1

function Get-DattoRMMAccountDevice {
<#
    .SYNOPSIS
        Fetches the devices of the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountDevice cmdlet invokes the GET method of the /v2/account/devices endpoint (Fetches the devices of the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER FilterId
        Optional. If applied, this filter exclusively determines the results.

    .PARAMETER Hostname
        Optional. Filters results based on the provided value using the LIKE operator. Partial matches are allowed.

    .PARAMETER DeviceType
        Optional. Filters results based on the provided value using the LIKE operator. Partial matches are allowed.

    .PARAMETER OperatingSystem
        Optional. Filters results based on the provided value using the LIKE operator. Partial matches are allowed.

    .PARAMETER SiteName
        Optional. Filters results based on the provided value using the LIKE operator. Partial matches are allowed.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountDevice

        Returns the result of the /v2/account/devices endpoint

    .EXAMPLE
        Get-DattoRMMAccountDevice -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/devices endpoint

    .EXAMPLE
        Get-DattoRMMAccountDevice -AllResults

        Returns every item from the /v2/account/devices endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/devices

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountDevice.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [string]$Hostname,

        [Parameter(Mandatory = $false)]
        [string]$DeviceType,

        [Parameter(Mandatory = $false)]
        [string]$OperatingSystem,

        [Parameter(Mandatory = $false)]
        [string]$SiteName,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/devices"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountDevice.ps1' 121
#Region '.\Public\Account\Get-DattoRMMAccountDnetSiteMapping.ps1' -1

function Get-DattoRMMAccountDnetSiteMapping {
<#
    .SYNOPSIS
        Fetches the sites records with its mapped dnet network id for the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountDnetSiteMapping cmdlet invokes the GET method of the /v2/account/dnet-site-mappings endpoint (Fetches the sites records with its mapped dnet network id for the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping

        Returns the result of the /v2/account/dnet-site-mappings endpoint

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/dnet-site-mappings endpoint

    .EXAMPLE
        Get-DattoRMMAccountDnetSiteMapping -AllResults

        Returns every item from the /v2/account/dnet-site-mappings endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/dnet-site-mappings

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountDnetSiteMapping.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/dnet-site-mappings"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountDnetSiteMapping.ps1' 91
#Region '.\Public\Account\Get-DattoRMMAccountSite.ps1' -1

function Get-DattoRMMAccountSite {
<#
    .SYNOPSIS
        Fetches the site records of the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountSite cmdlet invokes the GET method of the /v2/account/sites endpoint (Fetches the site records of the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER SiteName
        Optional. Filters results based on the provided value using the LIKE operator. Partial matches are allowed.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountSite

        Returns the result of the /v2/account/sites endpoint

    .EXAMPLE
        Get-DattoRMMAccountSite -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/sites endpoint

    .EXAMPLE
        Get-DattoRMMAccountSite -AllResults

        Returns every item from the /v2/account/sites endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/sites

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountSite.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [string]$SiteName,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/sites"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountSite.ps1' 97
#Region '.\Public\Account\Get-DattoRMMAccountUser.ps1' -1

function Get-DattoRMMAccountUser {
<#
    .SYNOPSIS
        Fetches the authentication users records of the authenticated user's account

    .DESCRIPTION
        The Get-DattoRMMAccountUser cmdlet invokes the GET method of the /v2/account/users endpoint (Fetches the authentication users records of the authenticated user's account)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountUser

        Returns the result of the /v2/account/users endpoint

    .EXAMPLE
        Get-DattoRMMAccountUser -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/users endpoint

    .EXAMPLE
        Get-DattoRMMAccountUser -AllResults

        Returns every item from the /v2/account/users endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/users

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountUser.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/users"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountUser.ps1' 91
#Region '.\Public\Account\Get-DattoRMMAccountVariable.ps1' -1

function Get-DattoRMMAccountVariable {
<#
    .SYNOPSIS
        Fetches the account variables

    .DESCRIPTION
        The Get-DattoRMMAccountVariable cmdlet invokes the GET method of the /v2/account/variables endpoint (Fetches the account variables)

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAccountVariable

        Returns the result of the /v2/account/variables endpoint

    .EXAMPLE
        Get-DattoRMMAccountVariable -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/account/variables endpoint

    .EXAMPLE
        Get-DattoRMMAccountVariable -AllResults

        Returns every item from the /v2/account/variables endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/account/variables

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountVariable.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/account/variables"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Account\Get-DattoRMMAccountVariable.ps1' 91
#Region '.\Public\Account\New-DattoRMMAccountVariable.ps1' -1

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
#EndRegion '.\Public\Account\New-DattoRMMAccountVariable.ps1' 105
#Region '.\Public\Account\Remove-DattoRMMAccountVariable.ps1' -1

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
#EndRegion '.\Public\Account\Remove-DattoRMMAccountVariable.ps1' 72
#Region '.\Public\Account\Set-DattoRMMAccountVariable.ps1' -1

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
#EndRegion '.\Public\Account\Set-DattoRMMAccountVariable.ps1' 107
#Region '.\Public\ActivityLogs\Get-DattoRMMActivityLog.ps1' -1

function Get-DattoRMMActivityLog {
<#
    .SYNOPSIS
        Fetches the activity logs

    .DESCRIPTION
        The Get-DattoRMMActivityLog cmdlet invokes the GET method of the /v2/activity-logs endpoint (Fetches the activity logs)

        By default the API returns the activity logs of the last 15 minutes, use -From & -Until to define another time range

    .PARAMETER Size
        Specifies the number of records to be returned

    .PARAMETER Order
        Specifies the order in which records should be returned based on their creation date

        Allowed values:
        'asc', 'desc'

    .PARAMETER SearchAfter
        Acts as a pointer to determine the starting point for returning records from the database. It is not advised to set this parameter manually. Instead, it is recommended to utilize the 'prevPage' and 'nextPage' URLs that are returned in the response where this parameter in already included.

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

        Allowed values:
        'next', 'previous'

    .PARAMETER From
        Defines the UTC start date for fetching data. By default API returns logs from last 15 minutes. Format: yyyy-MM-ddTHH:mm:ssZ

        The date is converted to UTC & sent in the format yyyy-MM-ddTHH:mm:ssZ

    .PARAMETER Until
        Defines the UTC end date for fetching data. Format: yyyy-MM-ddTHH:mm:ssZ

        The date is converted to UTC & sent in the format yyyy-MM-ddTHH:mm:ssZ

    .PARAMETER Entities
        Filters the returned activity logs based on their type. It can take multiple values separated by comma

        Allowed values:
        'device', 'user'

    .PARAMETER Categories
        Filters the returned activity logs based on their category. It can take multiple values separated by comma

    .PARAMETER Actions
        Filters the returned activity logs based on their action. It can take multiple values separated by comma

    .PARAMETER SiteIds
        Filters the returned activity logs based on the site they were created in. It can take multiple values separated by comma

    .PARAMETER UserIds
        Filters the returned activity logs based on the user they are associated with. It can take multiple values separated by comma

    .PARAMETER SearchQuery
        Enter queries using single words, phrases, terms containing wildcards or boolean operators, fuzzy searches, grouped searches, or special characters. See Activity Log for more details.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMActivityLog

        Returns the result of the /v2/activity-logs endpoint

    .EXAMPLE
        Get-DattoRMMActivityLog -AllResults

        Returns every item from the /v2/activity-logs endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/activity-logs

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/ActivityLogs/Get-DattoRMMActivityLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [int64]$Size,

        [Parameter(Mandatory = $false)]
        [ValidateSet('asc', 'desc')]
        [string]$Order,

        [Parameter(Mandatory = $false)]
        [string[]]$SearchAfter,

        [Parameter(Mandatory = $false)]
        [ValidateSet('next', 'previous')]
        [string]$Page,

        [Parameter(Mandatory = $false)]
        [datetime]$From,

        [Parameter(Mandatory = $false)]
        [datetime]$Until,

        [Parameter(Mandatory = $false)]
        [ValidateSet('device', 'user')]
        [string[]]$Entities,

        [Parameter(Mandatory = $false)]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [string[]]$Actions,

        [Parameter(Mandatory = $false)]
        [int64[]]$SiteIds,

        [Parameter(Mandatory = $false)]
        [int64[]]$UserIds,

        [Parameter(Mandatory = $false)]
        [string]$SearchQuery,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/activity-logs"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\ActivityLogs\Get-DattoRMMActivityLog.ps1' 162
#Region '.\Public\Alert\Get-DattoRMMAlert.ps1' -1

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
#EndRegion '.\Public\Alert\Get-DattoRMMAlert.ps1' 68
#Region '.\Public\Alert\Set-DattoRMMAlert.ps1' -1

function Set-DattoRMMAlert {
<#
    .SYNOPSIS
        Resolves the alert identified by the given alert Uid / Alerts can no longer be muted, as of the 8.9.0 release / Alerts can no longer be un-muted, as of the 8.9.0 release

    .DESCRIPTION
        Parameter set [ Resolve ] - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/resolve endpoint (Resolves the alert identified by the given alert Uid)

        Parameter set [ Mute ] (-Mute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

        This endpoint is deprecated by Datto and may be removed in a future API version

        Parameter set [ Unmute ] (-Unmute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

        This endpoint is deprecated by Datto and may be removed in a future API version

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER AlertUid
        The UID of the alert

    .PARAMETER Mute
        Uses the POST /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

    .PARAMETER Unmute
        Uses the POST /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/resolve endpoint without sending it

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Mute -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/mute endpoint without sending it

    .EXAMPLE
        Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Unmute -WhatIf

        Shows the POST request to the /v2/alert/{alertUid}/unmute endpoint without sending it

    .NOTES
        Endpoint : POST /v2/alert/{alertUid}/resolve
        Endpoint : POST /v2/alert/{alertUid}/mute
        Endpoint : POST /v2/alert/{alertUid}/unmute

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Alert/Set-DattoRMMAlert.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Resolve', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Resolve')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Mute')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Unmute')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$AlertUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Mute')]
        [switch]$Mute,

        [Parameter(Mandatory = $true, ParameterSetName = 'Unmute')]
        [switch]$Unmute,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'Resolve' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/resolve"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
            'Mute' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/mute"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
            'Unmute' {
                $ResourceUri = "/v2/alert/$([System.Uri]::EscapeDataString($AlertUid))/unmute"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'AlertUid', 'Mute', 'Unmute'
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Alert\Set-DattoRMMAlert.ps1' 118
#Region '.\Public\Audit\Get-DattoRMMAuditDevice.ps1' -1

function Get-DattoRMMAuditDevice {
<#
    .SYNOPSIS
        Fetches audit data of the generic device identified the given device Uid / Fetches audited software of the generic device identified the given device Uid / Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX

    .DESCRIPTION
        Parameter set [ ByDeviceUid ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid} endpoint (Fetches audit data of the generic device identified the given device Uid)

        The device class must be of type "device".

        Parameter set [ Software ] (-Software) - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

        The device class must be of type "device".

        Parameter set [ ByMacAddress ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/macAddress/{macAddress} endpoint (Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX)

        The device class must be of type "device".

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER MacAddress
        The MAC address of the device in the format XXXXXXXXXXXX

    .PARAMETER Software
        Uses the GET /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/audit/device/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software

        Returns the result of the /v2/audit/device/{deviceUid}/software endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/audit/device/{deviceUid}/software endpoint

    .EXAMPLE
        Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -AllResults

        Returns every item from the /v2/audit/device/{deviceUid}/software endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMAuditDevice -MacAddress '001122334455'

        Returns the result of the /v2/audit/device/macAddress/{macAddress} endpoint

    .NOTES
        Endpoint : GET /v2/audit/device/{deviceUid}
        Endpoint : GET /v2/audit/device/{deviceUid}/software
        Endpoint : GET /v2/audit/device/macAddress/{macAddress}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByDeviceUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDeviceUid')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Software')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByMacAddress')]
        [ValidateNotNullOrEmpty()]
        [string]$MacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $true, ParameterSetName = 'Software')]
        [switch]$Software,

        [Parameter(Mandatory = $false, ParameterSetName = 'Software')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByDeviceUid' {
                $ResourceUri = "/v2/audit/device/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Software'
            }
            'Software' {
                $ResourceUri = "/v2/audit/device/$([System.Uri]::EscapeDataString($DeviceUid))/software"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Software'
            }
            'ByMacAddress' {
                $ResourceUri = "/v2/audit/device/macAddress/$([System.Uri]::EscapeDataString($MacAddress))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'MacAddress', 'Software'
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Audit\Get-DattoRMMAuditDevice.ps1' 147
#Region '.\Public\Audit\Get-DattoRMMAuditESXI.ps1' -1

function Get-DattoRMMAuditESXI {
<#
    .SYNOPSIS
        Fetches audit data of the ESXi host identified the given device Uid

    .DESCRIPTION
        The Get-DattoRMMAuditESXI cmdlet invokes the GET method of the /v2/audit/esxihost/{deviceUid} endpoint (Fetches audit data of the ESXi host identified the given device Uid)

        The device class must be of type "esxihost".

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAuditESXI -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/audit/esxihost/{deviceUid} endpoint

    .NOTES
        Endpoint : GET /v2/audit/esxihost/{deviceUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditESXI.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/audit/esxihost/$([System.Uri]::EscapeDataString($DeviceUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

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
#EndRegion '.\Public\Audit\Get-DattoRMMAuditESXI.ps1' 70
#Region '.\Public\Audit\Get-DattoRMMAuditPrint.ps1' -1

function Get-DattoRMMAuditPrint {
<#
    .SYNOPSIS
        Fetches audit data of the printer identified the given device Uid

    .DESCRIPTION
        The Get-DattoRMMAuditPrint cmdlet invokes the GET method of the /v2/audit/printer/{deviceUid} endpoint (Fetches audit data of the printer identified the given device Uid)

        The device class must be of type "printer".

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMAuditPrint -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/audit/printer/{deviceUid} endpoint

    .NOTES
        Endpoint : GET /v2/audit/printer/{deviceUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditPrint.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/audit/printer/$([System.Uri]::EscapeDataString($DeviceUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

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
#EndRegion '.\Public\Audit\Get-DattoRMMAuditPrint.ps1' 70
#Region '.\Public\Device\Get-DattoRMMDevice.ps1' -1

function Get-DattoRMMDevice {
<#
    .SYNOPSIS
        Fetches data of the device identified by the given device Uid / Fetches data of the device identified by the given device Id / Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX

    .DESCRIPTION
        Parameter set [ ByDeviceUid ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/{deviceUid} endpoint (Fetches data of the device identified by the given device Uid)

        Parameter set [ ById ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/id/{deviceId} endpoint (Fetches data of the device identified by the given device Id)

        Parameter set [ ByMacAddress ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/macAddress/{macAddress} endpoint (Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX)

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER DeviceId
        The ID of the device

    .PARAMETER MacAddress
        The MAC address of the device in the format XXXXXXXXXXXX

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDevice -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMDevice -DeviceId 12345

        Returns the result of the /v2/device/id/{deviceId} endpoint

    .EXAMPLE
        Get-DattoRMMDevice -MacAddress '001122334455'

        Returns the result of the /v2/device/macAddress/{macAddress} endpoint

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}
        Endpoint : GET /v2/device/id/{deviceId}
        Endpoint : GET /v2/device/macAddress/{macAddress}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByDeviceUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDeviceUid')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DeviceId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByMacAddress')]
        [ValidateNotNullOrEmpty()]
        [string]$MacAddress,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByDeviceUid' {
                $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'
            }
            'ById' {
                $ResourceUri = "/v2/device/id/$([System.Uri]::EscapeDataString($DeviceId))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceId'
            }
            'ByMacAddress' {
                $ResourceUri = "/v2/device/macAddress/$([System.Uri]::EscapeDataString($MacAddress))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'MacAddress'
            }
        }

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
#EndRegion '.\Public\Device\Get-DattoRMMDevice.ps1' 111
#Region '.\Public\Device\Get-DattoRMMDeviceAlert.ps1' -1

function Get-DattoRMMDeviceAlert {
<#
    .SYNOPSIS
        Fetches the open alerts of the device identified by the given device Uid / Fetches the resolved alerts of the device identified by the given device Uid

    .DESCRIPTION
        -AlertType Open - The Get-DattoRMMDeviceAlert cmdlet invokes the GET method of the /v2/device/{deviceUid}/alerts/open endpoint (Fetches the open alerts of the device identified by the given device Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

        -AlertType Resolved - The Get-DattoRMMDeviceAlert cmdlet invokes the GET method of the /v2/device/{deviceUid}/alerts/resolved endpoint (Fetches the resolved alerts of the device identified by the given device Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Muted
        Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

    .PARAMETER AlertType
        Defines which alerts are returned

        Open = GET /v2/device/{deviceUid}/alerts/open
        Resolved = GET /v2/device/{deviceUid}/alerts/resolved
        All = every endpoint above, the results are returned one after the other

        Default value: Open

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/device/{deviceUid}/alerts/open endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved

        Returns the result of the /v2/device/{deviceUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -AllResults

        Returns every item from the /v2/device/{deviceUid}/alerts/resolved endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMDeviceAlert -DeviceUid '00000000-0000-0000-0000-000000000000' -AlertType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}/alerts/open
        Endpoint : GET /v2/device/{deviceUid}/alerts/resolved

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDeviceAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$Muted,

        [Parameter(Mandatory = $false)]
        [ValidateSet('All', 'Open', 'Resolved')]
        [string]$AlertType = 'Open',

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUris = switch ($AlertType) {
            'All' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/open", "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/resolved" }
            'Open' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/open" }
            'Resolved' { "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/alerts/resolved" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'AlertType'

        foreach ($ResourceUri in $ResourceUris) {

            $InvokeParams = @{
                Method      = 'GET'
                ResourceURI = $ResourceUri
                UriFilter   = $UriParameters
                AllResults  = $AllResults
                Raw         = $Raw
            }

            Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            Invoke-DattoRMMRequest @InvokeParams

        }

    }

    end {}

}
#EndRegion '.\Public\Device\Get-DattoRMMDeviceAlert.ps1' 153
#Region '.\Public\Device\Get-DattoRMMDevicePatch.ps1' -1

function Get-DattoRMMDevicePatch {
<#
    .SYNOPSIS
        Fetches the patches of the device identified by the given device Uid

    .DESCRIPTION
        The Get-DattoRMMDevicePatch cmdlet invokes the GET method of the /v2/device/{deviceUid}/patches endpoint (Fetches the patches of the device identified by the given device Uid)

        Returns a paginated list of patches for the device. The optional installStatus parameter filters results by INSTALLED, APPROVED_PENDING or NOT_APPROVED. When omitted, all patches for the device are returned.

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER InstallStatus
        Returns only the patches with the defined install status

        Allowed values:
        'INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatch -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/device/{deviceUid}/patches endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}/patches

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevicePatch.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [ValidateSet('INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED')]
        [string]$InstallStatus,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/patches"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Device\Get-DattoRMMDevicePatch.ps1' 111
#Region '.\Public\Device\Get-DattoRMMDevicePatchPolicy.ps1' -1

function Get-DattoRMMDevicePatchPolicy {
<#
    .SYNOPSIS
        Fetches the patch-management policies of the device identified by the given device Uid

    .DESCRIPTION
        The Get-DattoRMMDevicePatchPolicy cmdlet invokes the GET method of the /v2/device/{deviceUid}/policies/patch-management endpoint (Fetches the patch-management policies of the device identified by the given device Uid)

        Returns a paginated list of patch policies associated with the device, with each policy grouped into scope, schedule, power, approval and rebootBehavior sections. If the device's site overrides an account policy, the site override is returned.

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/device/{deviceUid}/policies/patch-management endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/policies/patch-management endpoint

    .EXAMPLE
        Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/device/{deviceUid}/policies/patch-management endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/device/{deviceUid}/policies/patch-management

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevicePatchPolicy.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/policies/patch-management"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Device\Get-DattoRMMDevicePatchPolicy.ps1' 101
#Region '.\Public\Device\Move-DattoRMMDevice.ps1' -1

function Move-DattoRMMDevice {
<#
    .SYNOPSIS
        Moves a device from one site to another site

    .DESCRIPTION
        The Move-DattoRMMDevice cmdlet invokes the PUT method of the /v2/device/{deviceUid}/site/{siteUid} endpoint (Moves a device from one site to another site)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device to move to a different site

    .PARAMETER SiteUid
        The UID of the target site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Move-DattoRMMDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/site/{siteUid} endpoint without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/site/{siteUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Move-DattoRMMDevice.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/site/$([System.Uri]::EscapeDataString($SiteUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'SiteUid'

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Device\Move-DattoRMMDevice.ps1' 78
#Region '.\Public\Device\New-DattoRMMDeviceJob.ps1' -1

function New-DattoRMMDeviceJob {
<#
    .SYNOPSIS
        Creates a quick job on the device identified by the given device Uid

    .DESCRIPTION
        The New-DattoRMMDeviceJob cmdlet invokes the PUT method of the /v2/device/{deviceUid}/quickjob endpoint (Creates a quick job on the device identified by the given device Uid)

        The quick job runs the defined component on the device

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER JobName
        The name of the quick job

    .PARAMETER JobComponent
        Job component request data

        Accepts a hashtable with the following properties:
        - componentUid (string) - Component UID. List of components for the account could be retrieved via account resource
        - variables (array)

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMDeviceJob -DeviceUid '00000000-0000-0000-0000-000000000000' -JobName 'Example' -JobComponent @{} -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/quickjob endpoint without sending it

    .EXAMPLE
        New-DattoRMMDeviceJob -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/quickjob

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/New-DattoRMMDeviceJob.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [ValidateNotNullOrEmpty()]
        [string]$JobName,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [hashtable]$JobComponent,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/quickjob"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'JobName', 'JobComponent', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('JobName')) { $HasData = $true; $RequestData['jobName'] = $JobName }
            if ($PSBoundParameters.ContainsKey('JobComponent')) { $HasData = $true; $RequestData['jobComponent'] = $JobComponent }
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
#EndRegion '.\Public\Device\New-DattoRMMDeviceJob.ps1' 114
#Region '.\Public\Device\New-DattoRMMDevicePatchNow.ps1' -1

function New-DattoRMMDevicePatchNow {
<#
    .SYNOPSIS
        Execute Patch Now action against selected Patch Management Policy on the device identified by given device Uid

    .DESCRIPTION
        The New-DattoRMMDevicePatchNow cmdlet invokes the PUT method of the /v2/device/{deviceUid}/patch-now endpoint (Execute Patch Now action against selected Patch Management Policy on the device identified by given device Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER PolicyUid
        UID of the Patch Management policy to run

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        New-DattoRMMDevicePatchNow -DeviceUid '00000000-0000-0000-0000-000000000000' -PolicyUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v2/device/{deviceUid}/patch-now endpoint without sending it

    .EXAMPLE
        New-DattoRMMDevicePatchNow -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the PUT request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : PUT /v2/device/{deviceUid}/patch-now

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/New-DattoRMMDevicePatchNow.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [ValidateNotNullOrEmpty()]
        [string]$PolicyUid,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/patch-now"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'PolicyUid', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('PolicyUid')) { $HasData = $true; $RequestData['policyUid'] = $PolicyUid }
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
#EndRegion '.\Public\Device\New-DattoRMMDevicePatchNow.ps1' 101
#Region '.\Public\Device\Set-DattoRMMDeviceUDF.ps1' -1

function Set-DattoRMMDeviceUDF {
<#
    .SYNOPSIS
        Sets the user defined fields of a device identified by the given device Uid

    .DESCRIPTION
        The Set-DattoRMMDeviceUDF cmdlet invokes the POST method of the /v2/device/{deviceUid}/udf endpoint (Sets the user defined fields of a device identified by the given device Uid)

        All UDF values are accepted as strings. Any user defined field supplied with an empty or null value will be deleted. All user defined fields not supplied will retain their current values. The API attempts to parse string values into their configured types (BOOLEAN/NUMBER/DATE). If a value cannot be parsed to match its configured type, it will be stored as a string and flagged as a type mismatch.

        Every user defined field has its own parameter (-Udf1, -Udf2, etc.) in the 'Fields' parameter set, or the fields are sent as a whole with the -Data parameter (or from the pipeline) in the 'Data' parameter set, such as -Data @{ udf1 = 'Value' }. A field with an empty value is cleared & fields that are not sent keep their current value. At least one field must be defined

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Udf1
        The value of user defined field 1, an empty value clears the field

    .PARAMETER Udf2
        The value of user defined field 2, an empty value clears the field

    .PARAMETER Udf3
        The value of user defined field 3, an empty value clears the field

    .PARAMETER Udf4
        The value of user defined field 4, an empty value clears the field

    .PARAMETER Udf5
        The value of user defined field 5, an empty value clears the field

    .PARAMETER Udf6
        The value of user defined field 6, an empty value clears the field

    .PARAMETER Udf7
        The value of user defined field 7, an empty value clears the field

    .PARAMETER Udf8
        The value of user defined field 8, an empty value clears the field

    .PARAMETER Udf9
        The value of user defined field 9, an empty value clears the field

    .PARAMETER Udf10
        The value of user defined field 10, an empty value clears the field

    .PARAMETER Udf11
        The value of user defined field 11, an empty value clears the field

    .PARAMETER Udf12
        The value of user defined field 12, an empty value clears the field

    .PARAMETER Udf13
        The value of user defined field 13, an empty value clears the field

    .PARAMETER Udf14
        The value of user defined field 14, an empty value clears the field

    .PARAMETER Udf15
        The value of user defined field 15, an empty value clears the field

    .PARAMETER Udf16
        The value of user defined field 16, an empty value clears the field

    .PARAMETER Udf17
        The value of user defined field 17, an empty value clears the field

    .PARAMETER Udf18
        The value of user defined field 18, an empty value clears the field

    .PARAMETER Udf19
        The value of user defined field 19, an empty value clears the field

    .PARAMETER Udf20
        The value of user defined field 20, an empty value clears the field

    .PARAMETER Udf21
        The value of user defined field 21, an empty value clears the field

    .PARAMETER Udf22
        The value of user defined field 22, an empty value clears the field

    .PARAMETER Udf23
        The value of user defined field 23, an empty value clears the field

    .PARAMETER Udf24
        The value of user defined field 24, an empty value clears the field

    .PARAMETER Udf25
        The value of user defined field 25, an empty value clears the field

    .PARAMETER Udf26
        The value of user defined field 26, an empty value clears the field

    .PARAMETER Udf27
        The value of user defined field 27, an empty value clears the field

    .PARAMETER Udf28
        The value of user defined field 28, an empty value clears the field

    .PARAMETER Udf29
        The value of user defined field 29, an empty value clears the field

    .PARAMETER Udf30
        The value of user defined field 30, an empty value clears the field

    .PARAMETER Udf31
        The value of user defined field 31, an empty value clears the field

    .PARAMETER Udf32
        The value of user defined field 32, an empty value clears the field

    .PARAMETER Udf33
        The value of user defined field 33, an empty value clears the field

    .PARAMETER Udf34
        The value of user defined field 34, an empty value clears the field

    .PARAMETER Udf35
        The value of user defined field 35, an empty value clears the field

    .PARAMETER Udf36
        The value of user defined field 36, an empty value clears the field

    .PARAMETER Udf37
        The value of user defined field 37, an empty value clears the field

    .PARAMETER Udf38
        The value of user defined field 38, an empty value clears the field

    .PARAMETER Udf39
        The value of user defined field 39, an empty value clears the field

    .PARAMETER Udf40
        The value of user defined field 40, an empty value clears the field

    .PARAMETER Udf41
        The value of user defined field 41, an empty value clears the field

    .PARAMETER Udf42
        The value of user defined field 42, an empty value clears the field

    .PARAMETER Udf43
        The value of user defined field 43, an empty value clears the field

    .PARAMETER Udf44
        The value of user defined field 44, an empty value clears the field

    .PARAMETER Udf45
        The value of user defined field 45, an empty value clears the field

    .PARAMETER Udf46
        The value of user defined field 46, an empty value clears the field

    .PARAMETER Udf47
        The value of user defined field 47, an empty value clears the field

    .PARAMETER Udf48
        The value of user defined field 48, an empty value clears the field

    .PARAMETER Udf49
        The value of user defined field 49, an empty value clears the field

    .PARAMETER Udf50
        The value of user defined field 50, an empty value clears the field

    .PARAMETER Udf51
        The value of user defined field 51, an empty value clears the field

    .PARAMETER Udf52
        The value of user defined field 52, an empty value clears the field

    .PARAMETER Udf53
        The value of user defined field 53, an empty value clears the field

    .PARAMETER Udf54
        The value of user defined field 54, an empty value clears the field

    .PARAMETER Udf55
        The value of user defined field 55, an empty value clears the field

    .PARAMETER Udf56
        The value of user defined field 56, an empty value clears the field

    .PARAMETER Udf57
        The value of user defined field 57, an empty value clears the field

    .PARAMETER Udf58
        The value of user defined field 58, an empty value clears the field

    .PARAMETER Udf59
        The value of user defined field 59, an empty value clears the field

    .PARAMETER Udf60
        The value of user defined field 60, an empty value clears the field

    .PARAMETER Udf61
        The value of user defined field 61, an empty value clears the field

    .PARAMETER Udf62
        The value of user defined field 62, an empty value clears the field

    .PARAMETER Udf63
        The value of user defined field 63, an empty value clears the field

    .PARAMETER Udf64
        The value of user defined field 64, an empty value clears the field

    .PARAMETER Udf65
        The value of user defined field 65, an empty value clears the field

    .PARAMETER Udf66
        The value of user defined field 66, an empty value clears the field

    .PARAMETER Udf67
        The value of user defined field 67, an empty value clears the field

    .PARAMETER Udf68
        The value of user defined field 68, an empty value clears the field

    .PARAMETER Udf69
        The value of user defined field 69, an empty value clears the field

    .PARAMETER Udf70
        The value of user defined field 70, an empty value clears the field

    .PARAMETER Udf71
        The value of user defined field 71, an empty value clears the field

    .PARAMETER Udf72
        The value of user defined field 72, an empty value clears the field

    .PARAMETER Udf73
        The value of user defined field 73, an empty value clears the field

    .PARAMETER Udf74
        The value of user defined field 74, an empty value clears the field

    .PARAMETER Udf75
        The value of user defined field 75, an empty value clears the field

    .PARAMETER Udf76
        The value of user defined field 76, an empty value clears the field

    .PARAMETER Udf77
        The value of user defined field 77, an empty value clears the field

    .PARAMETER Udf78
        The value of user defined field 78, an empty value clears the field

    .PARAMETER Udf79
        The value of user defined field 79, an empty value clears the field

    .PARAMETER Udf80
        The value of user defined field 80, an empty value clears the field

    .PARAMETER Udf81
        The value of user defined field 81, an empty value clears the field

    .PARAMETER Udf82
        The value of user defined field 82, an empty value clears the field

    .PARAMETER Udf83
        The value of user defined field 83, an empty value clears the field

    .PARAMETER Udf84
        The value of user defined field 84, an empty value clears the field

    .PARAMETER Udf85
        The value of user defined field 85, an empty value clears the field

    .PARAMETER Udf86
        The value of user defined field 86, an empty value clears the field

    .PARAMETER Udf87
        The value of user defined field 87, an empty value clears the field

    .PARAMETER Udf88
        The value of user defined field 88, an empty value clears the field

    .PARAMETER Udf89
        The value of user defined field 89, an empty value clears the field

    .PARAMETER Udf90
        The value of user defined field 90, an empty value clears the field

    .PARAMETER Udf91
        The value of user defined field 91, an empty value clears the field

    .PARAMETER Udf92
        The value of user defined field 92, an empty value clears the field

    .PARAMETER Udf93
        The value of user defined field 93, an empty value clears the field

    .PARAMETER Udf94
        The value of user defined field 94, an empty value clears the field

    .PARAMETER Udf95
        The value of user defined field 95, an empty value clears the field

    .PARAMETER Udf96
        The value of user defined field 96, an empty value clears the field

    .PARAMETER Udf97
        The value of user defined field 97, an empty value clears the field

    .PARAMETER Udf98
        The value of user defined field 98, an empty value clears the field

    .PARAMETER Udf99
        The value of user defined field 99, an empty value clears the field

    .PARAMETER Udf100
        The value of user defined field 100, an empty value clears the field

    .PARAMETER Udf101
        The value of user defined field 101, an empty value clears the field

    .PARAMETER Udf102
        The value of user defined field 102, an empty value clears the field

    .PARAMETER Udf103
        The value of user defined field 103, an empty value clears the field

    .PARAMETER Udf104
        The value of user defined field 104, an empty value clears the field

    .PARAMETER Udf105
        The value of user defined field 105, an empty value clears the field

    .PARAMETER Udf106
        The value of user defined field 106, an empty value clears the field

    .PARAMETER Udf107
        The value of user defined field 107, an empty value clears the field

    .PARAMETER Udf108
        The value of user defined field 108, an empty value clears the field

    .PARAMETER Udf109
        The value of user defined field 109, an empty value clears the field

    .PARAMETER Udf110
        The value of user defined field 110, an empty value clears the field

    .PARAMETER Udf111
        The value of user defined field 111, an empty value clears the field

    .PARAMETER Udf112
        The value of user defined field 112, an empty value clears the field

    .PARAMETER Udf113
        The value of user defined field 113, an empty value clears the field

    .PARAMETER Udf114
        The value of user defined field 114, an empty value clears the field

    .PARAMETER Udf115
        The value of user defined field 115, an empty value clears the field

    .PARAMETER Udf116
        The value of user defined field 116, an empty value clears the field

    .PARAMETER Udf117
        The value of user defined field 117, an empty value clears the field

    .PARAMETER Udf118
        The value of user defined field 118, an empty value clears the field

    .PARAMETER Udf119
        The value of user defined field 119, an empty value clears the field

    .PARAMETER Udf120
        The value of user defined field 120, an empty value clears the field

    .PARAMETER Udf121
        The value of user defined field 121, an empty value clears the field

    .PARAMETER Udf122
        The value of user defined field 122, an empty value clears the field

    .PARAMETER Udf123
        The value of user defined field 123, an empty value clears the field

    .PARAMETER Udf124
        The value of user defined field 124, an empty value clears the field

    .PARAMETER Udf125
        The value of user defined field 125, an empty value clears the field

    .PARAMETER Udf126
        The value of user defined field 126, an empty value clears the field

    .PARAMETER Udf127
        The value of user defined field 127, an empty value clears the field

    .PARAMETER Udf128
        The value of user defined field 128, an empty value clears the field

    .PARAMETER Udf129
        The value of user defined field 129, an empty value clears the field

    .PARAMETER Udf130
        The value of user defined field 130, an empty value clears the field

    .PARAMETER Udf131
        The value of user defined field 131, an empty value clears the field

    .PARAMETER Udf132
        The value of user defined field 132, an empty value clears the field

    .PARAMETER Udf133
        The value of user defined field 133, an empty value clears the field

    .PARAMETER Udf134
        The value of user defined field 134, an empty value clears the field

    .PARAMETER Udf135
        The value of user defined field 135, an empty value clears the field

    .PARAMETER Udf136
        The value of user defined field 136, an empty value clears the field

    .PARAMETER Udf137
        The value of user defined field 137, an empty value clears the field

    .PARAMETER Udf138
        The value of user defined field 138, an empty value clears the field

    .PARAMETER Udf139
        The value of user defined field 139, an empty value clears the field

    .PARAMETER Udf140
        The value of user defined field 140, an empty value clears the field

    .PARAMETER Udf141
        The value of user defined field 141, an empty value clears the field

    .PARAMETER Udf142
        The value of user defined field 142, an empty value clears the field

    .PARAMETER Udf143
        The value of user defined field 143, an empty value clears the field

    .PARAMETER Udf144
        The value of user defined field 144, an empty value clears the field

    .PARAMETER Udf145
        The value of user defined field 145, an empty value clears the field

    .PARAMETER Udf146
        The value of user defined field 146, an empty value clears the field

    .PARAMETER Udf147
        The value of user defined field 147, an empty value clears the field

    .PARAMETER Udf148
        The value of user defined field 148, an empty value clears the field

    .PARAMETER Udf149
        The value of user defined field 149, an empty value clears the field

    .PARAMETER Udf150
        The value of user defined field 150, an empty value clears the field

    .PARAMETER Udf151
        The value of user defined field 151, an empty value clears the field

    .PARAMETER Udf152
        The value of user defined field 152, an empty value clears the field

    .PARAMETER Udf153
        The value of user defined field 153, an empty value clears the field

    .PARAMETER Udf154
        The value of user defined field 154, an empty value clears the field

    .PARAMETER Udf155
        The value of user defined field 155, an empty value clears the field

    .PARAMETER Udf156
        The value of user defined field 156, an empty value clears the field

    .PARAMETER Udf157
        The value of user defined field 157, an empty value clears the field

    .PARAMETER Udf158
        The value of user defined field 158, an empty value clears the field

    .PARAMETER Udf159
        The value of user defined field 159, an empty value clears the field

    .PARAMETER Udf160
        The value of user defined field 160, an empty value clears the field

    .PARAMETER Udf161
        The value of user defined field 161, an empty value clears the field

    .PARAMETER Udf162
        The value of user defined field 162, an empty value clears the field

    .PARAMETER Udf163
        The value of user defined field 163, an empty value clears the field

    .PARAMETER Udf164
        The value of user defined field 164, an empty value clears the field

    .PARAMETER Udf165
        The value of user defined field 165, an empty value clears the field

    .PARAMETER Udf166
        The value of user defined field 166, an empty value clears the field

    .PARAMETER Udf167
        The value of user defined field 167, an empty value clears the field

    .PARAMETER Udf168
        The value of user defined field 168, an empty value clears the field

    .PARAMETER Udf169
        The value of user defined field 169, an empty value clears the field

    .PARAMETER Udf170
        The value of user defined field 170, an empty value clears the field

    .PARAMETER Udf171
        The value of user defined field 171, an empty value clears the field

    .PARAMETER Udf172
        The value of user defined field 172, an empty value clears the field

    .PARAMETER Udf173
        The value of user defined field 173, an empty value clears the field

    .PARAMETER Udf174
        The value of user defined field 174, an empty value clears the field

    .PARAMETER Udf175
        The value of user defined field 175, an empty value clears the field

    .PARAMETER Udf176
        The value of user defined field 176, an empty value clears the field

    .PARAMETER Udf177
        The value of user defined field 177, an empty value clears the field

    .PARAMETER Udf178
        The value of user defined field 178, an empty value clears the field

    .PARAMETER Udf179
        The value of user defined field 179, an empty value clears the field

    .PARAMETER Udf180
        The value of user defined field 180, an empty value clears the field

    .PARAMETER Udf181
        The value of user defined field 181, an empty value clears the field

    .PARAMETER Udf182
        The value of user defined field 182, an empty value clears the field

    .PARAMETER Udf183
        The value of user defined field 183, an empty value clears the field

    .PARAMETER Udf184
        The value of user defined field 184, an empty value clears the field

    .PARAMETER Udf185
        The value of user defined field 185, an empty value clears the field

    .PARAMETER Udf186
        The value of user defined field 186, an empty value clears the field

    .PARAMETER Udf187
        The value of user defined field 187, an empty value clears the field

    .PARAMETER Udf188
        The value of user defined field 188, an empty value clears the field

    .PARAMETER Udf189
        The value of user defined field 189, an empty value clears the field

    .PARAMETER Udf190
        The value of user defined field 190, an empty value clears the field

    .PARAMETER Udf191
        The value of user defined field 191, an empty value clears the field

    .PARAMETER Udf192
        The value of user defined field 192, an empty value clears the field

    .PARAMETER Udf193
        The value of user defined field 193, an empty value clears the field

    .PARAMETER Udf194
        The value of user defined field 194, an empty value clears the field

    .PARAMETER Udf195
        The value of user defined field 195, an empty value clears the field

    .PARAMETER Udf196
        The value of user defined field 196, an empty value clears the field

    .PARAMETER Udf197
        The value of user defined field 197, an empty value clears the field

    .PARAMETER Udf198
        The value of user defined field 198, an empty value clears the field

    .PARAMETER Udf199
        The value of user defined field 199, an empty value clears the field

    .PARAMETER Udf200
        The value of user defined field 200, an empty value clears the field

    .PARAMETER Udf201
        The value of user defined field 201, an empty value clears the field

    .PARAMETER Udf202
        The value of user defined field 202, an empty value clears the field

    .PARAMETER Udf203
        The value of user defined field 203, an empty value clears the field

    .PARAMETER Udf204
        The value of user defined field 204, an empty value clears the field

    .PARAMETER Udf205
        The value of user defined field 205, an empty value clears the field

    .PARAMETER Udf206
        The value of user defined field 206, an empty value clears the field

    .PARAMETER Udf207
        The value of user defined field 207, an empty value clears the field

    .PARAMETER Udf208
        The value of user defined field 208, an empty value clears the field

    .PARAMETER Udf209
        The value of user defined field 209, an empty value clears the field

    .PARAMETER Udf210
        The value of user defined field 210, an empty value clears the field

    .PARAMETER Udf211
        The value of user defined field 211, an empty value clears the field

    .PARAMETER Udf212
        The value of user defined field 212, an empty value clears the field

    .PARAMETER Udf213
        The value of user defined field 213, an empty value clears the field

    .PARAMETER Udf214
        The value of user defined field 214, an empty value clears the field

    .PARAMETER Udf215
        The value of user defined field 215, an empty value clears the field

    .PARAMETER Udf216
        The value of user defined field 216, an empty value clears the field

    .PARAMETER Udf217
        The value of user defined field 217, an empty value clears the field

    .PARAMETER Udf218
        The value of user defined field 218, an empty value clears the field

    .PARAMETER Udf219
        The value of user defined field 219, an empty value clears the field

    .PARAMETER Udf220
        The value of user defined field 220, an empty value clears the field

    .PARAMETER Udf221
        The value of user defined field 221, an empty value clears the field

    .PARAMETER Udf222
        The value of user defined field 222, an empty value clears the field

    .PARAMETER Udf223
        The value of user defined field 223, an empty value clears the field

    .PARAMETER Udf224
        The value of user defined field 224, an empty value clears the field

    .PARAMETER Udf225
        The value of user defined field 225, an empty value clears the field

    .PARAMETER Udf226
        The value of user defined field 226, an empty value clears the field

    .PARAMETER Udf227
        The value of user defined field 227, an empty value clears the field

    .PARAMETER Udf228
        The value of user defined field 228, an empty value clears the field

    .PARAMETER Udf229
        The value of user defined field 229, an empty value clears the field

    .PARAMETER Udf230
        The value of user defined field 230, an empty value clears the field

    .PARAMETER Udf231
        The value of user defined field 231, an empty value clears the field

    .PARAMETER Udf232
        The value of user defined field 232, an empty value clears the field

    .PARAMETER Udf233
        The value of user defined field 233, an empty value clears the field

    .PARAMETER Udf234
        The value of user defined field 234, an empty value clears the field

    .PARAMETER Udf235
        The value of user defined field 235, an empty value clears the field

    .PARAMETER Udf236
        The value of user defined field 236, an empty value clears the field

    .PARAMETER Udf237
        The value of user defined field 237, an empty value clears the field

    .PARAMETER Udf238
        The value of user defined field 238, an empty value clears the field

    .PARAMETER Udf239
        The value of user defined field 239, an empty value clears the field

    .PARAMETER Udf240
        The value of user defined field 240, an empty value clears the field

    .PARAMETER Udf241
        The value of user defined field 241, an empty value clears the field

    .PARAMETER Udf242
        The value of user defined field 242, an empty value clears the field

    .PARAMETER Udf243
        The value of user defined field 243, an empty value clears the field

    .PARAMETER Udf244
        The value of user defined field 244, an empty value clears the field

    .PARAMETER Udf245
        The value of user defined field 245, an empty value clears the field

    .PARAMETER Udf246
        The value of user defined field 246, an empty value clears the field

    .PARAMETER Udf247
        The value of user defined field 247, an empty value clears the field

    .PARAMETER Udf248
        The value of user defined field 248, an empty value clears the field

    .PARAMETER Udf249
        The value of user defined field 249, an empty value clears the field

    .PARAMETER Udf250
        The value of user defined field 250, an empty value clears the field

    .PARAMETER Udf251
        The value of user defined field 251, an empty value clears the field

    .PARAMETER Udf252
        The value of user defined field 252, an empty value clears the field

    .PARAMETER Udf253
        The value of user defined field 253, an empty value clears the field

    .PARAMETER Udf254
        The value of user defined field 254, an empty value clears the field

    .PARAMETER Udf255
        The value of user defined field 255, an empty value clears the field

    .PARAMETER Udf256
        The value of user defined field 256, an empty value clears the field

    .PARAMETER Udf257
        The value of user defined field 257, an empty value clears the field

    .PARAMETER Udf258
        The value of user defined field 258, an empty value clears the field

    .PARAMETER Udf259
        The value of user defined field 259, an empty value clears the field

    .PARAMETER Udf260
        The value of user defined field 260, an empty value clears the field

    .PARAMETER Udf261
        The value of user defined field 261, an empty value clears the field

    .PARAMETER Udf262
        The value of user defined field 262, an empty value clears the field

    .PARAMETER Udf263
        The value of user defined field 263, an empty value clears the field

    .PARAMETER Udf264
        The value of user defined field 264, an empty value clears the field

    .PARAMETER Udf265
        The value of user defined field 265, an empty value clears the field

    .PARAMETER Udf266
        The value of user defined field 266, an empty value clears the field

    .PARAMETER Udf267
        The value of user defined field 267, an empty value clears the field

    .PARAMETER Udf268
        The value of user defined field 268, an empty value clears the field

    .PARAMETER Udf269
        The value of user defined field 269, an empty value clears the field

    .PARAMETER Udf270
        The value of user defined field 270, an empty value clears the field

    .PARAMETER Udf271
        The value of user defined field 271, an empty value clears the field

    .PARAMETER Udf272
        The value of user defined field 272, an empty value clears the field

    .PARAMETER Udf273
        The value of user defined field 273, an empty value clears the field

    .PARAMETER Udf274
        The value of user defined field 274, an empty value clears the field

    .PARAMETER Udf275
        The value of user defined field 275, an empty value clears the field

    .PARAMETER Udf276
        The value of user defined field 276, an empty value clears the field

    .PARAMETER Udf277
        The value of user defined field 277, an empty value clears the field

    .PARAMETER Udf278
        The value of user defined field 278, an empty value clears the field

    .PARAMETER Udf279
        The value of user defined field 279, an empty value clears the field

    .PARAMETER Udf280
        The value of user defined field 280, an empty value clears the field

    .PARAMETER Udf281
        The value of user defined field 281, an empty value clears the field

    .PARAMETER Udf282
        The value of user defined field 282, an empty value clears the field

    .PARAMETER Udf283
        The value of user defined field 283, an empty value clears the field

    .PARAMETER Udf284
        The value of user defined field 284, an empty value clears the field

    .PARAMETER Udf285
        The value of user defined field 285, an empty value clears the field

    .PARAMETER Udf286
        The value of user defined field 286, an empty value clears the field

    .PARAMETER Udf287
        The value of user defined field 287, an empty value clears the field

    .PARAMETER Udf288
        The value of user defined field 288, an empty value clears the field

    .PARAMETER Udf289
        The value of user defined field 289, an empty value clears the field

    .PARAMETER Udf290
        The value of user defined field 290, an empty value clears the field

    .PARAMETER Udf291
        The value of user defined field 291, an empty value clears the field

    .PARAMETER Udf292
        The value of user defined field 292, an empty value clears the field

    .PARAMETER Udf293
        The value of user defined field 293, an empty value clears the field

    .PARAMETER Udf294
        The value of user defined field 294, an empty value clears the field

    .PARAMETER Udf295
        The value of user defined field 295, an empty value clears the field

    .PARAMETER Udf296
        The value of user defined field 296, an empty value clears the field

    .PARAMETER Udf297
        The value of user defined field 297, an empty value clears the field

    .PARAMETER Udf298
        The value of user defined field 298, an empty value clears the field

    .PARAMETER Udf299
        The value of user defined field 299, an empty value clears the field

    .PARAMETER Udf300
        The value of user defined field 300, an empty value clears the field

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Udf1 'Example' -Udf2 '' -WhatIf

        Shows the POST request to the /v2/device/{deviceUid}/udf endpoint without sending it

    .EXAMPLE
        Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Data @{ udf1 = 'Example' } -WhatIf

        Shows the POST request with the request body defined in the -Data parameter without sending it

    .NOTES
        Endpoint : POST /v2/device/{deviceUid}/udf

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Set-DattoRMMDeviceUDF.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Fields', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Fields')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf1,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf2,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf3,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf4,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf5,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf6,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf7,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf8,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf9,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf10,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf11,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf12,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf13,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf14,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf15,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf16,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf17,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf18,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf19,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf20,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf21,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf22,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf23,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf24,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf25,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf26,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf27,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf28,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf29,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf30,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf31,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf32,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf33,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf34,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf35,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf36,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf37,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf38,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf39,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf40,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf41,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf42,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf43,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf44,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf45,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf46,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf47,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf48,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf49,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf50,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf51,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf52,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf53,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf54,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf55,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf56,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf57,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf58,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf59,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf60,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf61,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf62,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf63,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf64,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf65,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf66,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf67,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf68,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf69,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf70,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf71,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf72,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf73,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf74,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf75,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf76,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf77,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf78,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf79,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf80,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf81,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf82,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf83,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf84,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf85,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf86,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf87,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf88,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf89,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf90,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf91,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf92,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf93,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf94,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf95,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf96,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf97,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf98,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf99,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf100,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf101,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf102,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf103,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf104,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf105,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf106,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf107,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf108,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf109,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf110,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf111,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf112,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf113,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf114,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf115,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf116,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf117,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf118,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf119,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf120,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf121,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf122,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf123,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf124,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf125,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf126,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf127,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf128,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf129,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf130,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf131,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf132,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf133,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf134,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf135,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf136,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf137,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf138,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf139,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf140,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf141,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf142,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf143,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf144,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf145,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf146,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf147,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf148,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf149,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf150,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf151,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf152,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf153,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf154,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf155,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf156,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf157,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf158,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf159,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf160,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf161,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf162,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf163,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf164,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf165,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf166,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf167,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf168,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf169,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf170,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf171,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf172,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf173,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf174,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf175,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf176,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf177,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf178,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf179,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf180,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf181,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf182,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf183,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf184,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf185,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf186,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf187,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf188,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf189,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf190,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf191,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf192,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf193,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf194,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf195,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf196,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf197,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf198,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf199,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf200,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf201,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf202,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf203,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf204,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf205,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf206,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf207,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf208,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf209,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf210,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf211,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf212,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf213,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf214,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf215,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf216,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf217,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf218,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf219,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf220,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf221,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf222,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf223,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf224,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf225,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf226,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf227,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf228,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf229,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf230,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf231,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf232,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf233,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf234,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf235,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf236,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf237,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf238,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf239,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf240,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf241,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf242,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf243,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf244,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf245,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf246,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf247,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf248,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf249,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf250,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf251,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf252,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf253,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf254,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf255,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf256,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf257,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf258,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf259,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf260,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf261,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf262,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf263,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf264,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf265,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf266,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf267,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf268,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf269,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf270,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf271,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf272,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf273,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf274,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf275,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf276,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf277,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf278,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf279,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf280,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf281,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf282,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf283,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf284,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf285,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf286,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf287,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf288,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf289,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf290,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf291,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf292,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf293,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf294,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf295,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf296,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf297,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf298,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf299,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf300,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/udf"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Udf1', 'Udf2', 'Udf3', 'Udf4', 'Udf5', 'Udf6', 'Udf7', 'Udf8', 'Udf9', 'Udf10', 'Udf11', 'Udf12', 'Udf13', 'Udf14', 'Udf15', 'Udf16', 'Udf17', 'Udf18', 'Udf19', 'Udf20', 'Udf21', 'Udf22', 'Udf23', 'Udf24', 'Udf25', 'Udf26', 'Udf27', 'Udf28', 'Udf29', 'Udf30', 'Udf31', 'Udf32', 'Udf33', 'Udf34', 'Udf35', 'Udf36', 'Udf37', 'Udf38', 'Udf39', 'Udf40', 'Udf41', 'Udf42', 'Udf43', 'Udf44', 'Udf45', 'Udf46', 'Udf47', 'Udf48', 'Udf49', 'Udf50', 'Udf51', 'Udf52', 'Udf53', 'Udf54', 'Udf55', 'Udf56', 'Udf57', 'Udf58', 'Udf59', 'Udf60', 'Udf61', 'Udf62', 'Udf63', 'Udf64', 'Udf65', 'Udf66', 'Udf67', 'Udf68', 'Udf69', 'Udf70', 'Udf71', 'Udf72', 'Udf73', 'Udf74', 'Udf75', 'Udf76', 'Udf77', 'Udf78', 'Udf79', 'Udf80', 'Udf81', 'Udf82', 'Udf83', 'Udf84', 'Udf85', 'Udf86', 'Udf87', 'Udf88', 'Udf89', 'Udf90', 'Udf91', 'Udf92', 'Udf93', 'Udf94', 'Udf95', 'Udf96', 'Udf97', 'Udf98', 'Udf99', 'Udf100', 'Udf101', 'Udf102', 'Udf103', 'Udf104', 'Udf105', 'Udf106', 'Udf107', 'Udf108', 'Udf109', 'Udf110', 'Udf111', 'Udf112', 'Udf113', 'Udf114', 'Udf115', 'Udf116', 'Udf117', 'Udf118', 'Udf119', 'Udf120', 'Udf121', 'Udf122', 'Udf123', 'Udf124', 'Udf125', 'Udf126', 'Udf127', 'Udf128', 'Udf129', 'Udf130', 'Udf131', 'Udf132', 'Udf133', 'Udf134', 'Udf135', 'Udf136', 'Udf137', 'Udf138', 'Udf139', 'Udf140', 'Udf141', 'Udf142', 'Udf143', 'Udf144', 'Udf145', 'Udf146', 'Udf147', 'Udf148', 'Udf149', 'Udf150', 'Udf151', 'Udf152', 'Udf153', 'Udf154', 'Udf155', 'Udf156', 'Udf157', 'Udf158', 'Udf159', 'Udf160', 'Udf161', 'Udf162', 'Udf163', 'Udf164', 'Udf165', 'Udf166', 'Udf167', 'Udf168', 'Udf169', 'Udf170', 'Udf171', 'Udf172', 'Udf173', 'Udf174', 'Udf175', 'Udf176', 'Udf177', 'Udf178', 'Udf179', 'Udf180', 'Udf181', 'Udf182', 'Udf183', 'Udf184', 'Udf185', 'Udf186', 'Udf187', 'Udf188', 'Udf189', 'Udf190', 'Udf191', 'Udf192', 'Udf193', 'Udf194', 'Udf195', 'Udf196', 'Udf197', 'Udf198', 'Udf199', 'Udf200', 'Udf201', 'Udf202', 'Udf203', 'Udf204', 'Udf205', 'Udf206', 'Udf207', 'Udf208', 'Udf209', 'Udf210', 'Udf211', 'Udf212', 'Udf213', 'Udf214', 'Udf215', 'Udf216', 'Udf217', 'Udf218', 'Udf219', 'Udf220', 'Udf221', 'Udf222', 'Udf223', 'Udf224', 'Udf225', 'Udf226', 'Udf227', 'Udf228', 'Udf229', 'Udf230', 'Udf231', 'Udf232', 'Udf233', 'Udf234', 'Udf235', 'Udf236', 'Udf237', 'Udf238', 'Udf239', 'Udf240', 'Udf241', 'Udf242', 'Udf243', 'Udf244', 'Udf245', 'Udf246', 'Udf247', 'Udf248', 'Udf249', 'Udf250', 'Udf251', 'Udf252', 'Udf253', 'Udf254', 'Udf255', 'Udf256', 'Udf257', 'Udf258', 'Udf259', 'Udf260', 'Udf261', 'Udf262', 'Udf263', 'Udf264', 'Udf265', 'Udf266', 'Udf267', 'Udf268', 'Udf269', 'Udf270', 'Udf271', 'Udf272', 'Udf273', 'Udf274', 'Udf275', 'Udf276', 'Udf277', 'Udf278', 'Udf279', 'Udf280', 'Udf281', 'Udf282', 'Udf283', 'Udf284', 'Udf285', 'Udf286', 'Udf287', 'Udf288', 'Udf289', 'Udf290', 'Udf291', 'Udf292', 'Udf293', 'Udf294', 'Udf295', 'Udf296', 'Udf297', 'Udf298', 'Udf299', 'Udf300', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Udf1')) { $HasData = $true; $RequestData['udf1'] = $Udf1 }
            if ($PSBoundParameters.ContainsKey('Udf2')) { $HasData = $true; $RequestData['udf2'] = $Udf2 }
            if ($PSBoundParameters.ContainsKey('Udf3')) { $HasData = $true; $RequestData['udf3'] = $Udf3 }
            if ($PSBoundParameters.ContainsKey('Udf4')) { $HasData = $true; $RequestData['udf4'] = $Udf4 }
            if ($PSBoundParameters.ContainsKey('Udf5')) { $HasData = $true; $RequestData['udf5'] = $Udf5 }
            if ($PSBoundParameters.ContainsKey('Udf6')) { $HasData = $true; $RequestData['udf6'] = $Udf6 }
            if ($PSBoundParameters.ContainsKey('Udf7')) { $HasData = $true; $RequestData['udf7'] = $Udf7 }
            if ($PSBoundParameters.ContainsKey('Udf8')) { $HasData = $true; $RequestData['udf8'] = $Udf8 }
            if ($PSBoundParameters.ContainsKey('Udf9')) { $HasData = $true; $RequestData['udf9'] = $Udf9 }
            if ($PSBoundParameters.ContainsKey('Udf10')) { $HasData = $true; $RequestData['udf10'] = $Udf10 }
            if ($PSBoundParameters.ContainsKey('Udf11')) { $HasData = $true; $RequestData['udf11'] = $Udf11 }
            if ($PSBoundParameters.ContainsKey('Udf12')) { $HasData = $true; $RequestData['udf12'] = $Udf12 }
            if ($PSBoundParameters.ContainsKey('Udf13')) { $HasData = $true; $RequestData['udf13'] = $Udf13 }
            if ($PSBoundParameters.ContainsKey('Udf14')) { $HasData = $true; $RequestData['udf14'] = $Udf14 }
            if ($PSBoundParameters.ContainsKey('Udf15')) { $HasData = $true; $RequestData['udf15'] = $Udf15 }
            if ($PSBoundParameters.ContainsKey('Udf16')) { $HasData = $true; $RequestData['udf16'] = $Udf16 }
            if ($PSBoundParameters.ContainsKey('Udf17')) { $HasData = $true; $RequestData['udf17'] = $Udf17 }
            if ($PSBoundParameters.ContainsKey('Udf18')) { $HasData = $true; $RequestData['udf18'] = $Udf18 }
            if ($PSBoundParameters.ContainsKey('Udf19')) { $HasData = $true; $RequestData['udf19'] = $Udf19 }
            if ($PSBoundParameters.ContainsKey('Udf20')) { $HasData = $true; $RequestData['udf20'] = $Udf20 }
            if ($PSBoundParameters.ContainsKey('Udf21')) { $HasData = $true; $RequestData['udf21'] = $Udf21 }
            if ($PSBoundParameters.ContainsKey('Udf22')) { $HasData = $true; $RequestData['udf22'] = $Udf22 }
            if ($PSBoundParameters.ContainsKey('Udf23')) { $HasData = $true; $RequestData['udf23'] = $Udf23 }
            if ($PSBoundParameters.ContainsKey('Udf24')) { $HasData = $true; $RequestData['udf24'] = $Udf24 }
            if ($PSBoundParameters.ContainsKey('Udf25')) { $HasData = $true; $RequestData['udf25'] = $Udf25 }
            if ($PSBoundParameters.ContainsKey('Udf26')) { $HasData = $true; $RequestData['udf26'] = $Udf26 }
            if ($PSBoundParameters.ContainsKey('Udf27')) { $HasData = $true; $RequestData['udf27'] = $Udf27 }
            if ($PSBoundParameters.ContainsKey('Udf28')) { $HasData = $true; $RequestData['udf28'] = $Udf28 }
            if ($PSBoundParameters.ContainsKey('Udf29')) { $HasData = $true; $RequestData['udf29'] = $Udf29 }
            if ($PSBoundParameters.ContainsKey('Udf30')) { $HasData = $true; $RequestData['udf30'] = $Udf30 }
            if ($PSBoundParameters.ContainsKey('Udf31')) { $HasData = $true; $RequestData['udf31'] = $Udf31 }
            if ($PSBoundParameters.ContainsKey('Udf32')) { $HasData = $true; $RequestData['udf32'] = $Udf32 }
            if ($PSBoundParameters.ContainsKey('Udf33')) { $HasData = $true; $RequestData['udf33'] = $Udf33 }
            if ($PSBoundParameters.ContainsKey('Udf34')) { $HasData = $true; $RequestData['udf34'] = $Udf34 }
            if ($PSBoundParameters.ContainsKey('Udf35')) { $HasData = $true; $RequestData['udf35'] = $Udf35 }
            if ($PSBoundParameters.ContainsKey('Udf36')) { $HasData = $true; $RequestData['udf36'] = $Udf36 }
            if ($PSBoundParameters.ContainsKey('Udf37')) { $HasData = $true; $RequestData['udf37'] = $Udf37 }
            if ($PSBoundParameters.ContainsKey('Udf38')) { $HasData = $true; $RequestData['udf38'] = $Udf38 }
            if ($PSBoundParameters.ContainsKey('Udf39')) { $HasData = $true; $RequestData['udf39'] = $Udf39 }
            if ($PSBoundParameters.ContainsKey('Udf40')) { $HasData = $true; $RequestData['udf40'] = $Udf40 }
            if ($PSBoundParameters.ContainsKey('Udf41')) { $HasData = $true; $RequestData['udf41'] = $Udf41 }
            if ($PSBoundParameters.ContainsKey('Udf42')) { $HasData = $true; $RequestData['udf42'] = $Udf42 }
            if ($PSBoundParameters.ContainsKey('Udf43')) { $HasData = $true; $RequestData['udf43'] = $Udf43 }
            if ($PSBoundParameters.ContainsKey('Udf44')) { $HasData = $true; $RequestData['udf44'] = $Udf44 }
            if ($PSBoundParameters.ContainsKey('Udf45')) { $HasData = $true; $RequestData['udf45'] = $Udf45 }
            if ($PSBoundParameters.ContainsKey('Udf46')) { $HasData = $true; $RequestData['udf46'] = $Udf46 }
            if ($PSBoundParameters.ContainsKey('Udf47')) { $HasData = $true; $RequestData['udf47'] = $Udf47 }
            if ($PSBoundParameters.ContainsKey('Udf48')) { $HasData = $true; $RequestData['udf48'] = $Udf48 }
            if ($PSBoundParameters.ContainsKey('Udf49')) { $HasData = $true; $RequestData['udf49'] = $Udf49 }
            if ($PSBoundParameters.ContainsKey('Udf50')) { $HasData = $true; $RequestData['udf50'] = $Udf50 }
            if ($PSBoundParameters.ContainsKey('Udf51')) { $HasData = $true; $RequestData['udf51'] = $Udf51 }
            if ($PSBoundParameters.ContainsKey('Udf52')) { $HasData = $true; $RequestData['udf52'] = $Udf52 }
            if ($PSBoundParameters.ContainsKey('Udf53')) { $HasData = $true; $RequestData['udf53'] = $Udf53 }
            if ($PSBoundParameters.ContainsKey('Udf54')) { $HasData = $true; $RequestData['udf54'] = $Udf54 }
            if ($PSBoundParameters.ContainsKey('Udf55')) { $HasData = $true; $RequestData['udf55'] = $Udf55 }
            if ($PSBoundParameters.ContainsKey('Udf56')) { $HasData = $true; $RequestData['udf56'] = $Udf56 }
            if ($PSBoundParameters.ContainsKey('Udf57')) { $HasData = $true; $RequestData['udf57'] = $Udf57 }
            if ($PSBoundParameters.ContainsKey('Udf58')) { $HasData = $true; $RequestData['udf58'] = $Udf58 }
            if ($PSBoundParameters.ContainsKey('Udf59')) { $HasData = $true; $RequestData['udf59'] = $Udf59 }
            if ($PSBoundParameters.ContainsKey('Udf60')) { $HasData = $true; $RequestData['udf60'] = $Udf60 }
            if ($PSBoundParameters.ContainsKey('Udf61')) { $HasData = $true; $RequestData['udf61'] = $Udf61 }
            if ($PSBoundParameters.ContainsKey('Udf62')) { $HasData = $true; $RequestData['udf62'] = $Udf62 }
            if ($PSBoundParameters.ContainsKey('Udf63')) { $HasData = $true; $RequestData['udf63'] = $Udf63 }
            if ($PSBoundParameters.ContainsKey('Udf64')) { $HasData = $true; $RequestData['udf64'] = $Udf64 }
            if ($PSBoundParameters.ContainsKey('Udf65')) { $HasData = $true; $RequestData['udf65'] = $Udf65 }
            if ($PSBoundParameters.ContainsKey('Udf66')) { $HasData = $true; $RequestData['udf66'] = $Udf66 }
            if ($PSBoundParameters.ContainsKey('Udf67')) { $HasData = $true; $RequestData['udf67'] = $Udf67 }
            if ($PSBoundParameters.ContainsKey('Udf68')) { $HasData = $true; $RequestData['udf68'] = $Udf68 }
            if ($PSBoundParameters.ContainsKey('Udf69')) { $HasData = $true; $RequestData['udf69'] = $Udf69 }
            if ($PSBoundParameters.ContainsKey('Udf70')) { $HasData = $true; $RequestData['udf70'] = $Udf70 }
            if ($PSBoundParameters.ContainsKey('Udf71')) { $HasData = $true; $RequestData['udf71'] = $Udf71 }
            if ($PSBoundParameters.ContainsKey('Udf72')) { $HasData = $true; $RequestData['udf72'] = $Udf72 }
            if ($PSBoundParameters.ContainsKey('Udf73')) { $HasData = $true; $RequestData['udf73'] = $Udf73 }
            if ($PSBoundParameters.ContainsKey('Udf74')) { $HasData = $true; $RequestData['udf74'] = $Udf74 }
            if ($PSBoundParameters.ContainsKey('Udf75')) { $HasData = $true; $RequestData['udf75'] = $Udf75 }
            if ($PSBoundParameters.ContainsKey('Udf76')) { $HasData = $true; $RequestData['udf76'] = $Udf76 }
            if ($PSBoundParameters.ContainsKey('Udf77')) { $HasData = $true; $RequestData['udf77'] = $Udf77 }
            if ($PSBoundParameters.ContainsKey('Udf78')) { $HasData = $true; $RequestData['udf78'] = $Udf78 }
            if ($PSBoundParameters.ContainsKey('Udf79')) { $HasData = $true; $RequestData['udf79'] = $Udf79 }
            if ($PSBoundParameters.ContainsKey('Udf80')) { $HasData = $true; $RequestData['udf80'] = $Udf80 }
            if ($PSBoundParameters.ContainsKey('Udf81')) { $HasData = $true; $RequestData['udf81'] = $Udf81 }
            if ($PSBoundParameters.ContainsKey('Udf82')) { $HasData = $true; $RequestData['udf82'] = $Udf82 }
            if ($PSBoundParameters.ContainsKey('Udf83')) { $HasData = $true; $RequestData['udf83'] = $Udf83 }
            if ($PSBoundParameters.ContainsKey('Udf84')) { $HasData = $true; $RequestData['udf84'] = $Udf84 }
            if ($PSBoundParameters.ContainsKey('Udf85')) { $HasData = $true; $RequestData['udf85'] = $Udf85 }
            if ($PSBoundParameters.ContainsKey('Udf86')) { $HasData = $true; $RequestData['udf86'] = $Udf86 }
            if ($PSBoundParameters.ContainsKey('Udf87')) { $HasData = $true; $RequestData['udf87'] = $Udf87 }
            if ($PSBoundParameters.ContainsKey('Udf88')) { $HasData = $true; $RequestData['udf88'] = $Udf88 }
            if ($PSBoundParameters.ContainsKey('Udf89')) { $HasData = $true; $RequestData['udf89'] = $Udf89 }
            if ($PSBoundParameters.ContainsKey('Udf90')) { $HasData = $true; $RequestData['udf90'] = $Udf90 }
            if ($PSBoundParameters.ContainsKey('Udf91')) { $HasData = $true; $RequestData['udf91'] = $Udf91 }
            if ($PSBoundParameters.ContainsKey('Udf92')) { $HasData = $true; $RequestData['udf92'] = $Udf92 }
            if ($PSBoundParameters.ContainsKey('Udf93')) { $HasData = $true; $RequestData['udf93'] = $Udf93 }
            if ($PSBoundParameters.ContainsKey('Udf94')) { $HasData = $true; $RequestData['udf94'] = $Udf94 }
            if ($PSBoundParameters.ContainsKey('Udf95')) { $HasData = $true; $RequestData['udf95'] = $Udf95 }
            if ($PSBoundParameters.ContainsKey('Udf96')) { $HasData = $true; $RequestData['udf96'] = $Udf96 }
            if ($PSBoundParameters.ContainsKey('Udf97')) { $HasData = $true; $RequestData['udf97'] = $Udf97 }
            if ($PSBoundParameters.ContainsKey('Udf98')) { $HasData = $true; $RequestData['udf98'] = $Udf98 }
            if ($PSBoundParameters.ContainsKey('Udf99')) { $HasData = $true; $RequestData['udf99'] = $Udf99 }
            if ($PSBoundParameters.ContainsKey('Udf100')) { $HasData = $true; $RequestData['udf100'] = $Udf100 }
            if ($PSBoundParameters.ContainsKey('Udf101')) { $HasData = $true; $RequestData['udf101'] = $Udf101 }
            if ($PSBoundParameters.ContainsKey('Udf102')) { $HasData = $true; $RequestData['udf102'] = $Udf102 }
            if ($PSBoundParameters.ContainsKey('Udf103')) { $HasData = $true; $RequestData['udf103'] = $Udf103 }
            if ($PSBoundParameters.ContainsKey('Udf104')) { $HasData = $true; $RequestData['udf104'] = $Udf104 }
            if ($PSBoundParameters.ContainsKey('Udf105')) { $HasData = $true; $RequestData['udf105'] = $Udf105 }
            if ($PSBoundParameters.ContainsKey('Udf106')) { $HasData = $true; $RequestData['udf106'] = $Udf106 }
            if ($PSBoundParameters.ContainsKey('Udf107')) { $HasData = $true; $RequestData['udf107'] = $Udf107 }
            if ($PSBoundParameters.ContainsKey('Udf108')) { $HasData = $true; $RequestData['udf108'] = $Udf108 }
            if ($PSBoundParameters.ContainsKey('Udf109')) { $HasData = $true; $RequestData['udf109'] = $Udf109 }
            if ($PSBoundParameters.ContainsKey('Udf110')) { $HasData = $true; $RequestData['udf110'] = $Udf110 }
            if ($PSBoundParameters.ContainsKey('Udf111')) { $HasData = $true; $RequestData['udf111'] = $Udf111 }
            if ($PSBoundParameters.ContainsKey('Udf112')) { $HasData = $true; $RequestData['udf112'] = $Udf112 }
            if ($PSBoundParameters.ContainsKey('Udf113')) { $HasData = $true; $RequestData['udf113'] = $Udf113 }
            if ($PSBoundParameters.ContainsKey('Udf114')) { $HasData = $true; $RequestData['udf114'] = $Udf114 }
            if ($PSBoundParameters.ContainsKey('Udf115')) { $HasData = $true; $RequestData['udf115'] = $Udf115 }
            if ($PSBoundParameters.ContainsKey('Udf116')) { $HasData = $true; $RequestData['udf116'] = $Udf116 }
            if ($PSBoundParameters.ContainsKey('Udf117')) { $HasData = $true; $RequestData['udf117'] = $Udf117 }
            if ($PSBoundParameters.ContainsKey('Udf118')) { $HasData = $true; $RequestData['udf118'] = $Udf118 }
            if ($PSBoundParameters.ContainsKey('Udf119')) { $HasData = $true; $RequestData['udf119'] = $Udf119 }
            if ($PSBoundParameters.ContainsKey('Udf120')) { $HasData = $true; $RequestData['udf120'] = $Udf120 }
            if ($PSBoundParameters.ContainsKey('Udf121')) { $HasData = $true; $RequestData['udf121'] = $Udf121 }
            if ($PSBoundParameters.ContainsKey('Udf122')) { $HasData = $true; $RequestData['udf122'] = $Udf122 }
            if ($PSBoundParameters.ContainsKey('Udf123')) { $HasData = $true; $RequestData['udf123'] = $Udf123 }
            if ($PSBoundParameters.ContainsKey('Udf124')) { $HasData = $true; $RequestData['udf124'] = $Udf124 }
            if ($PSBoundParameters.ContainsKey('Udf125')) { $HasData = $true; $RequestData['udf125'] = $Udf125 }
            if ($PSBoundParameters.ContainsKey('Udf126')) { $HasData = $true; $RequestData['udf126'] = $Udf126 }
            if ($PSBoundParameters.ContainsKey('Udf127')) { $HasData = $true; $RequestData['udf127'] = $Udf127 }
            if ($PSBoundParameters.ContainsKey('Udf128')) { $HasData = $true; $RequestData['udf128'] = $Udf128 }
            if ($PSBoundParameters.ContainsKey('Udf129')) { $HasData = $true; $RequestData['udf129'] = $Udf129 }
            if ($PSBoundParameters.ContainsKey('Udf130')) { $HasData = $true; $RequestData['udf130'] = $Udf130 }
            if ($PSBoundParameters.ContainsKey('Udf131')) { $HasData = $true; $RequestData['udf131'] = $Udf131 }
            if ($PSBoundParameters.ContainsKey('Udf132')) { $HasData = $true; $RequestData['udf132'] = $Udf132 }
            if ($PSBoundParameters.ContainsKey('Udf133')) { $HasData = $true; $RequestData['udf133'] = $Udf133 }
            if ($PSBoundParameters.ContainsKey('Udf134')) { $HasData = $true; $RequestData['udf134'] = $Udf134 }
            if ($PSBoundParameters.ContainsKey('Udf135')) { $HasData = $true; $RequestData['udf135'] = $Udf135 }
            if ($PSBoundParameters.ContainsKey('Udf136')) { $HasData = $true; $RequestData['udf136'] = $Udf136 }
            if ($PSBoundParameters.ContainsKey('Udf137')) { $HasData = $true; $RequestData['udf137'] = $Udf137 }
            if ($PSBoundParameters.ContainsKey('Udf138')) { $HasData = $true; $RequestData['udf138'] = $Udf138 }
            if ($PSBoundParameters.ContainsKey('Udf139')) { $HasData = $true; $RequestData['udf139'] = $Udf139 }
            if ($PSBoundParameters.ContainsKey('Udf140')) { $HasData = $true; $RequestData['udf140'] = $Udf140 }
            if ($PSBoundParameters.ContainsKey('Udf141')) { $HasData = $true; $RequestData['udf141'] = $Udf141 }
            if ($PSBoundParameters.ContainsKey('Udf142')) { $HasData = $true; $RequestData['udf142'] = $Udf142 }
            if ($PSBoundParameters.ContainsKey('Udf143')) { $HasData = $true; $RequestData['udf143'] = $Udf143 }
            if ($PSBoundParameters.ContainsKey('Udf144')) { $HasData = $true; $RequestData['udf144'] = $Udf144 }
            if ($PSBoundParameters.ContainsKey('Udf145')) { $HasData = $true; $RequestData['udf145'] = $Udf145 }
            if ($PSBoundParameters.ContainsKey('Udf146')) { $HasData = $true; $RequestData['udf146'] = $Udf146 }
            if ($PSBoundParameters.ContainsKey('Udf147')) { $HasData = $true; $RequestData['udf147'] = $Udf147 }
            if ($PSBoundParameters.ContainsKey('Udf148')) { $HasData = $true; $RequestData['udf148'] = $Udf148 }
            if ($PSBoundParameters.ContainsKey('Udf149')) { $HasData = $true; $RequestData['udf149'] = $Udf149 }
            if ($PSBoundParameters.ContainsKey('Udf150')) { $HasData = $true; $RequestData['udf150'] = $Udf150 }
            if ($PSBoundParameters.ContainsKey('Udf151')) { $HasData = $true; $RequestData['udf151'] = $Udf151 }
            if ($PSBoundParameters.ContainsKey('Udf152')) { $HasData = $true; $RequestData['udf152'] = $Udf152 }
            if ($PSBoundParameters.ContainsKey('Udf153')) { $HasData = $true; $RequestData['udf153'] = $Udf153 }
            if ($PSBoundParameters.ContainsKey('Udf154')) { $HasData = $true; $RequestData['udf154'] = $Udf154 }
            if ($PSBoundParameters.ContainsKey('Udf155')) { $HasData = $true; $RequestData['udf155'] = $Udf155 }
            if ($PSBoundParameters.ContainsKey('Udf156')) { $HasData = $true; $RequestData['udf156'] = $Udf156 }
            if ($PSBoundParameters.ContainsKey('Udf157')) { $HasData = $true; $RequestData['udf157'] = $Udf157 }
            if ($PSBoundParameters.ContainsKey('Udf158')) { $HasData = $true; $RequestData['udf158'] = $Udf158 }
            if ($PSBoundParameters.ContainsKey('Udf159')) { $HasData = $true; $RequestData['udf159'] = $Udf159 }
            if ($PSBoundParameters.ContainsKey('Udf160')) { $HasData = $true; $RequestData['udf160'] = $Udf160 }
            if ($PSBoundParameters.ContainsKey('Udf161')) { $HasData = $true; $RequestData['udf161'] = $Udf161 }
            if ($PSBoundParameters.ContainsKey('Udf162')) { $HasData = $true; $RequestData['udf162'] = $Udf162 }
            if ($PSBoundParameters.ContainsKey('Udf163')) { $HasData = $true; $RequestData['udf163'] = $Udf163 }
            if ($PSBoundParameters.ContainsKey('Udf164')) { $HasData = $true; $RequestData['udf164'] = $Udf164 }
            if ($PSBoundParameters.ContainsKey('Udf165')) { $HasData = $true; $RequestData['udf165'] = $Udf165 }
            if ($PSBoundParameters.ContainsKey('Udf166')) { $HasData = $true; $RequestData['udf166'] = $Udf166 }
            if ($PSBoundParameters.ContainsKey('Udf167')) { $HasData = $true; $RequestData['udf167'] = $Udf167 }
            if ($PSBoundParameters.ContainsKey('Udf168')) { $HasData = $true; $RequestData['udf168'] = $Udf168 }
            if ($PSBoundParameters.ContainsKey('Udf169')) { $HasData = $true; $RequestData['udf169'] = $Udf169 }
            if ($PSBoundParameters.ContainsKey('Udf170')) { $HasData = $true; $RequestData['udf170'] = $Udf170 }
            if ($PSBoundParameters.ContainsKey('Udf171')) { $HasData = $true; $RequestData['udf171'] = $Udf171 }
            if ($PSBoundParameters.ContainsKey('Udf172')) { $HasData = $true; $RequestData['udf172'] = $Udf172 }
            if ($PSBoundParameters.ContainsKey('Udf173')) { $HasData = $true; $RequestData['udf173'] = $Udf173 }
            if ($PSBoundParameters.ContainsKey('Udf174')) { $HasData = $true; $RequestData['udf174'] = $Udf174 }
            if ($PSBoundParameters.ContainsKey('Udf175')) { $HasData = $true; $RequestData['udf175'] = $Udf175 }
            if ($PSBoundParameters.ContainsKey('Udf176')) { $HasData = $true; $RequestData['udf176'] = $Udf176 }
            if ($PSBoundParameters.ContainsKey('Udf177')) { $HasData = $true; $RequestData['udf177'] = $Udf177 }
            if ($PSBoundParameters.ContainsKey('Udf178')) { $HasData = $true; $RequestData['udf178'] = $Udf178 }
            if ($PSBoundParameters.ContainsKey('Udf179')) { $HasData = $true; $RequestData['udf179'] = $Udf179 }
            if ($PSBoundParameters.ContainsKey('Udf180')) { $HasData = $true; $RequestData['udf180'] = $Udf180 }
            if ($PSBoundParameters.ContainsKey('Udf181')) { $HasData = $true; $RequestData['udf181'] = $Udf181 }
            if ($PSBoundParameters.ContainsKey('Udf182')) { $HasData = $true; $RequestData['udf182'] = $Udf182 }
            if ($PSBoundParameters.ContainsKey('Udf183')) { $HasData = $true; $RequestData['udf183'] = $Udf183 }
            if ($PSBoundParameters.ContainsKey('Udf184')) { $HasData = $true; $RequestData['udf184'] = $Udf184 }
            if ($PSBoundParameters.ContainsKey('Udf185')) { $HasData = $true; $RequestData['udf185'] = $Udf185 }
            if ($PSBoundParameters.ContainsKey('Udf186')) { $HasData = $true; $RequestData['udf186'] = $Udf186 }
            if ($PSBoundParameters.ContainsKey('Udf187')) { $HasData = $true; $RequestData['udf187'] = $Udf187 }
            if ($PSBoundParameters.ContainsKey('Udf188')) { $HasData = $true; $RequestData['udf188'] = $Udf188 }
            if ($PSBoundParameters.ContainsKey('Udf189')) { $HasData = $true; $RequestData['udf189'] = $Udf189 }
            if ($PSBoundParameters.ContainsKey('Udf190')) { $HasData = $true; $RequestData['udf190'] = $Udf190 }
            if ($PSBoundParameters.ContainsKey('Udf191')) { $HasData = $true; $RequestData['udf191'] = $Udf191 }
            if ($PSBoundParameters.ContainsKey('Udf192')) { $HasData = $true; $RequestData['udf192'] = $Udf192 }
            if ($PSBoundParameters.ContainsKey('Udf193')) { $HasData = $true; $RequestData['udf193'] = $Udf193 }
            if ($PSBoundParameters.ContainsKey('Udf194')) { $HasData = $true; $RequestData['udf194'] = $Udf194 }
            if ($PSBoundParameters.ContainsKey('Udf195')) { $HasData = $true; $RequestData['udf195'] = $Udf195 }
            if ($PSBoundParameters.ContainsKey('Udf196')) { $HasData = $true; $RequestData['udf196'] = $Udf196 }
            if ($PSBoundParameters.ContainsKey('Udf197')) { $HasData = $true; $RequestData['udf197'] = $Udf197 }
            if ($PSBoundParameters.ContainsKey('Udf198')) { $HasData = $true; $RequestData['udf198'] = $Udf198 }
            if ($PSBoundParameters.ContainsKey('Udf199')) { $HasData = $true; $RequestData['udf199'] = $Udf199 }
            if ($PSBoundParameters.ContainsKey('Udf200')) { $HasData = $true; $RequestData['udf200'] = $Udf200 }
            if ($PSBoundParameters.ContainsKey('Udf201')) { $HasData = $true; $RequestData['udf201'] = $Udf201 }
            if ($PSBoundParameters.ContainsKey('Udf202')) { $HasData = $true; $RequestData['udf202'] = $Udf202 }
            if ($PSBoundParameters.ContainsKey('Udf203')) { $HasData = $true; $RequestData['udf203'] = $Udf203 }
            if ($PSBoundParameters.ContainsKey('Udf204')) { $HasData = $true; $RequestData['udf204'] = $Udf204 }
            if ($PSBoundParameters.ContainsKey('Udf205')) { $HasData = $true; $RequestData['udf205'] = $Udf205 }
            if ($PSBoundParameters.ContainsKey('Udf206')) { $HasData = $true; $RequestData['udf206'] = $Udf206 }
            if ($PSBoundParameters.ContainsKey('Udf207')) { $HasData = $true; $RequestData['udf207'] = $Udf207 }
            if ($PSBoundParameters.ContainsKey('Udf208')) { $HasData = $true; $RequestData['udf208'] = $Udf208 }
            if ($PSBoundParameters.ContainsKey('Udf209')) { $HasData = $true; $RequestData['udf209'] = $Udf209 }
            if ($PSBoundParameters.ContainsKey('Udf210')) { $HasData = $true; $RequestData['udf210'] = $Udf210 }
            if ($PSBoundParameters.ContainsKey('Udf211')) { $HasData = $true; $RequestData['udf211'] = $Udf211 }
            if ($PSBoundParameters.ContainsKey('Udf212')) { $HasData = $true; $RequestData['udf212'] = $Udf212 }
            if ($PSBoundParameters.ContainsKey('Udf213')) { $HasData = $true; $RequestData['udf213'] = $Udf213 }
            if ($PSBoundParameters.ContainsKey('Udf214')) { $HasData = $true; $RequestData['udf214'] = $Udf214 }
            if ($PSBoundParameters.ContainsKey('Udf215')) { $HasData = $true; $RequestData['udf215'] = $Udf215 }
            if ($PSBoundParameters.ContainsKey('Udf216')) { $HasData = $true; $RequestData['udf216'] = $Udf216 }
            if ($PSBoundParameters.ContainsKey('Udf217')) { $HasData = $true; $RequestData['udf217'] = $Udf217 }
            if ($PSBoundParameters.ContainsKey('Udf218')) { $HasData = $true; $RequestData['udf218'] = $Udf218 }
            if ($PSBoundParameters.ContainsKey('Udf219')) { $HasData = $true; $RequestData['udf219'] = $Udf219 }
            if ($PSBoundParameters.ContainsKey('Udf220')) { $HasData = $true; $RequestData['udf220'] = $Udf220 }
            if ($PSBoundParameters.ContainsKey('Udf221')) { $HasData = $true; $RequestData['udf221'] = $Udf221 }
            if ($PSBoundParameters.ContainsKey('Udf222')) { $HasData = $true; $RequestData['udf222'] = $Udf222 }
            if ($PSBoundParameters.ContainsKey('Udf223')) { $HasData = $true; $RequestData['udf223'] = $Udf223 }
            if ($PSBoundParameters.ContainsKey('Udf224')) { $HasData = $true; $RequestData['udf224'] = $Udf224 }
            if ($PSBoundParameters.ContainsKey('Udf225')) { $HasData = $true; $RequestData['udf225'] = $Udf225 }
            if ($PSBoundParameters.ContainsKey('Udf226')) { $HasData = $true; $RequestData['udf226'] = $Udf226 }
            if ($PSBoundParameters.ContainsKey('Udf227')) { $HasData = $true; $RequestData['udf227'] = $Udf227 }
            if ($PSBoundParameters.ContainsKey('Udf228')) { $HasData = $true; $RequestData['udf228'] = $Udf228 }
            if ($PSBoundParameters.ContainsKey('Udf229')) { $HasData = $true; $RequestData['udf229'] = $Udf229 }
            if ($PSBoundParameters.ContainsKey('Udf230')) { $HasData = $true; $RequestData['udf230'] = $Udf230 }
            if ($PSBoundParameters.ContainsKey('Udf231')) { $HasData = $true; $RequestData['udf231'] = $Udf231 }
            if ($PSBoundParameters.ContainsKey('Udf232')) { $HasData = $true; $RequestData['udf232'] = $Udf232 }
            if ($PSBoundParameters.ContainsKey('Udf233')) { $HasData = $true; $RequestData['udf233'] = $Udf233 }
            if ($PSBoundParameters.ContainsKey('Udf234')) { $HasData = $true; $RequestData['udf234'] = $Udf234 }
            if ($PSBoundParameters.ContainsKey('Udf235')) { $HasData = $true; $RequestData['udf235'] = $Udf235 }
            if ($PSBoundParameters.ContainsKey('Udf236')) { $HasData = $true; $RequestData['udf236'] = $Udf236 }
            if ($PSBoundParameters.ContainsKey('Udf237')) { $HasData = $true; $RequestData['udf237'] = $Udf237 }
            if ($PSBoundParameters.ContainsKey('Udf238')) { $HasData = $true; $RequestData['udf238'] = $Udf238 }
            if ($PSBoundParameters.ContainsKey('Udf239')) { $HasData = $true; $RequestData['udf239'] = $Udf239 }
            if ($PSBoundParameters.ContainsKey('Udf240')) { $HasData = $true; $RequestData['udf240'] = $Udf240 }
            if ($PSBoundParameters.ContainsKey('Udf241')) { $HasData = $true; $RequestData['udf241'] = $Udf241 }
            if ($PSBoundParameters.ContainsKey('Udf242')) { $HasData = $true; $RequestData['udf242'] = $Udf242 }
            if ($PSBoundParameters.ContainsKey('Udf243')) { $HasData = $true; $RequestData['udf243'] = $Udf243 }
            if ($PSBoundParameters.ContainsKey('Udf244')) { $HasData = $true; $RequestData['udf244'] = $Udf244 }
            if ($PSBoundParameters.ContainsKey('Udf245')) { $HasData = $true; $RequestData['udf245'] = $Udf245 }
            if ($PSBoundParameters.ContainsKey('Udf246')) { $HasData = $true; $RequestData['udf246'] = $Udf246 }
            if ($PSBoundParameters.ContainsKey('Udf247')) { $HasData = $true; $RequestData['udf247'] = $Udf247 }
            if ($PSBoundParameters.ContainsKey('Udf248')) { $HasData = $true; $RequestData['udf248'] = $Udf248 }
            if ($PSBoundParameters.ContainsKey('Udf249')) { $HasData = $true; $RequestData['udf249'] = $Udf249 }
            if ($PSBoundParameters.ContainsKey('Udf250')) { $HasData = $true; $RequestData['udf250'] = $Udf250 }
            if ($PSBoundParameters.ContainsKey('Udf251')) { $HasData = $true; $RequestData['udf251'] = $Udf251 }
            if ($PSBoundParameters.ContainsKey('Udf252')) { $HasData = $true; $RequestData['udf252'] = $Udf252 }
            if ($PSBoundParameters.ContainsKey('Udf253')) { $HasData = $true; $RequestData['udf253'] = $Udf253 }
            if ($PSBoundParameters.ContainsKey('Udf254')) { $HasData = $true; $RequestData['udf254'] = $Udf254 }
            if ($PSBoundParameters.ContainsKey('Udf255')) { $HasData = $true; $RequestData['udf255'] = $Udf255 }
            if ($PSBoundParameters.ContainsKey('Udf256')) { $HasData = $true; $RequestData['udf256'] = $Udf256 }
            if ($PSBoundParameters.ContainsKey('Udf257')) { $HasData = $true; $RequestData['udf257'] = $Udf257 }
            if ($PSBoundParameters.ContainsKey('Udf258')) { $HasData = $true; $RequestData['udf258'] = $Udf258 }
            if ($PSBoundParameters.ContainsKey('Udf259')) { $HasData = $true; $RequestData['udf259'] = $Udf259 }
            if ($PSBoundParameters.ContainsKey('Udf260')) { $HasData = $true; $RequestData['udf260'] = $Udf260 }
            if ($PSBoundParameters.ContainsKey('Udf261')) { $HasData = $true; $RequestData['udf261'] = $Udf261 }
            if ($PSBoundParameters.ContainsKey('Udf262')) { $HasData = $true; $RequestData['udf262'] = $Udf262 }
            if ($PSBoundParameters.ContainsKey('Udf263')) { $HasData = $true; $RequestData['udf263'] = $Udf263 }
            if ($PSBoundParameters.ContainsKey('Udf264')) { $HasData = $true; $RequestData['udf264'] = $Udf264 }
            if ($PSBoundParameters.ContainsKey('Udf265')) { $HasData = $true; $RequestData['udf265'] = $Udf265 }
            if ($PSBoundParameters.ContainsKey('Udf266')) { $HasData = $true; $RequestData['udf266'] = $Udf266 }
            if ($PSBoundParameters.ContainsKey('Udf267')) { $HasData = $true; $RequestData['udf267'] = $Udf267 }
            if ($PSBoundParameters.ContainsKey('Udf268')) { $HasData = $true; $RequestData['udf268'] = $Udf268 }
            if ($PSBoundParameters.ContainsKey('Udf269')) { $HasData = $true; $RequestData['udf269'] = $Udf269 }
            if ($PSBoundParameters.ContainsKey('Udf270')) { $HasData = $true; $RequestData['udf270'] = $Udf270 }
            if ($PSBoundParameters.ContainsKey('Udf271')) { $HasData = $true; $RequestData['udf271'] = $Udf271 }
            if ($PSBoundParameters.ContainsKey('Udf272')) { $HasData = $true; $RequestData['udf272'] = $Udf272 }
            if ($PSBoundParameters.ContainsKey('Udf273')) { $HasData = $true; $RequestData['udf273'] = $Udf273 }
            if ($PSBoundParameters.ContainsKey('Udf274')) { $HasData = $true; $RequestData['udf274'] = $Udf274 }
            if ($PSBoundParameters.ContainsKey('Udf275')) { $HasData = $true; $RequestData['udf275'] = $Udf275 }
            if ($PSBoundParameters.ContainsKey('Udf276')) { $HasData = $true; $RequestData['udf276'] = $Udf276 }
            if ($PSBoundParameters.ContainsKey('Udf277')) { $HasData = $true; $RequestData['udf277'] = $Udf277 }
            if ($PSBoundParameters.ContainsKey('Udf278')) { $HasData = $true; $RequestData['udf278'] = $Udf278 }
            if ($PSBoundParameters.ContainsKey('Udf279')) { $HasData = $true; $RequestData['udf279'] = $Udf279 }
            if ($PSBoundParameters.ContainsKey('Udf280')) { $HasData = $true; $RequestData['udf280'] = $Udf280 }
            if ($PSBoundParameters.ContainsKey('Udf281')) { $HasData = $true; $RequestData['udf281'] = $Udf281 }
            if ($PSBoundParameters.ContainsKey('Udf282')) { $HasData = $true; $RequestData['udf282'] = $Udf282 }
            if ($PSBoundParameters.ContainsKey('Udf283')) { $HasData = $true; $RequestData['udf283'] = $Udf283 }
            if ($PSBoundParameters.ContainsKey('Udf284')) { $HasData = $true; $RequestData['udf284'] = $Udf284 }
            if ($PSBoundParameters.ContainsKey('Udf285')) { $HasData = $true; $RequestData['udf285'] = $Udf285 }
            if ($PSBoundParameters.ContainsKey('Udf286')) { $HasData = $true; $RequestData['udf286'] = $Udf286 }
            if ($PSBoundParameters.ContainsKey('Udf287')) { $HasData = $true; $RequestData['udf287'] = $Udf287 }
            if ($PSBoundParameters.ContainsKey('Udf288')) { $HasData = $true; $RequestData['udf288'] = $Udf288 }
            if ($PSBoundParameters.ContainsKey('Udf289')) { $HasData = $true; $RequestData['udf289'] = $Udf289 }
            if ($PSBoundParameters.ContainsKey('Udf290')) { $HasData = $true; $RequestData['udf290'] = $Udf290 }
            if ($PSBoundParameters.ContainsKey('Udf291')) { $HasData = $true; $RequestData['udf291'] = $Udf291 }
            if ($PSBoundParameters.ContainsKey('Udf292')) { $HasData = $true; $RequestData['udf292'] = $Udf292 }
            if ($PSBoundParameters.ContainsKey('Udf293')) { $HasData = $true; $RequestData['udf293'] = $Udf293 }
            if ($PSBoundParameters.ContainsKey('Udf294')) { $HasData = $true; $RequestData['udf294'] = $Udf294 }
            if ($PSBoundParameters.ContainsKey('Udf295')) { $HasData = $true; $RequestData['udf295'] = $Udf295 }
            if ($PSBoundParameters.ContainsKey('Udf296')) { $HasData = $true; $RequestData['udf296'] = $Udf296 }
            if ($PSBoundParameters.ContainsKey('Udf297')) { $HasData = $true; $RequestData['udf297'] = $Udf297 }
            if ($PSBoundParameters.ContainsKey('Udf298')) { $HasData = $true; $RequestData['udf298'] = $Udf298 }
            if ($PSBoundParameters.ContainsKey('Udf299')) { $HasData = $true; $RequestData['udf299'] = $Udf299 }
            if ($PSBoundParameters.ContainsKey('Udf300')) { $HasData = $true; $RequestData['udf300'] = $Udf300 }
        }
        if (-not $HasData) { throw "[ $FunctionName ] - Define at least one field parameter (such as -Udf1, -Udf2) or the -Data parameter" }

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
#EndRegion '.\Public\Device\Set-DattoRMMDeviceUDF.ps1' 2198
#Region '.\Public\Device\Set-DattoRMMDeviceWarranty.ps1' -1

function Set-DattoRMMDeviceWarranty {
<#
    .SYNOPSIS
        Sets the warranty of a device identified by the given device Uid

    .DESCRIPTION
        The Set-DattoRMMDeviceWarranty cmdlet invokes the POST method of the /v2/device/{deviceUid}/warranty endpoint (Sets the warranty of a device identified by the given device Uid)

        The warrantyDate field should be a ISO 8601 string with this format: yyyy-mm-dd. The warranty date can also be set to null.

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER WarrantyDate
        The warranty expiration date in the format yyyy-MM-dd, an empty value removes the warranty date

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMDeviceWarranty -DeviceUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the POST request to the /v2/device/{deviceUid}/warranty endpoint without sending it

    .EXAMPLE
        Set-DattoRMMDeviceWarranty -DeviceUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/device/{deviceUid}/warranty

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Set-DattoRMMDeviceWarranty.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$WarrantyDate,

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

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/warranty"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'WarrantyDate', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('WarrantyDate')) { $HasData = $true; $RequestData['warrantyDate'] = $WarrantyDate }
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
#EndRegion '.\Public\Device\Set-DattoRMMDeviceWarranty.ps1' 102
#Region '.\Public\Filter\Get-DattoRMMFilter.ps1' -1

function Get-DattoRMMFilter {
<#
    .SYNOPSIS
        Fetches the default device filters / Fetches the custom device filters for the user (using administrator role)

    .DESCRIPTION
        -FilterType Default - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/default-filters endpoint (Fetches the default device filters)

        -FilterType Custom - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/custom-filters endpoint (Fetches the custom device filters for the user (using administrator role))

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER FilterType
        Defines which device filters are returned

        Default = GET /v2/filter/default-filters
        Custom = GET /v2/filter/custom-filters
        All = every endpoint above, the results are returned one after the other

        Default value: Default

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMFilter

        Returns the result of the /v2/filter/default-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/filter/default-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -AllResults

        Returns every item from the /v2/filter/default-filters endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom

        Returns the result of the /v2/filter/custom-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/filter/custom-filters endpoint

    .EXAMPLE
        Get-DattoRMMFilter -FilterType Custom -AllResults

        Returns every item from the /v2/filter/custom-filters endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMFilter -FilterType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/filter/default-filters
        Endpoint : GET /v2/filter/custom-filters

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Filter/Get-DattoRMMFilter.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [ValidateSet('All', 'Default', 'Custom')]
        [string]$FilterType = 'Default',

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUris = switch ($FilterType) {
            'All' { "/v2/filter/default-filters", "/v2/filter/custom-filters" }
            'Default' { "/v2/filter/default-filters" }
            'Custom' { "/v2/filter/custom-filters" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'FilterType'

        foreach ($ResourceUri in $ResourceUris) {

            $InvokeParams = @{
                Method      = 'GET'
                ResourceURI = $ResourceUri
                UriFilter   = $UriParameters
                AllResults  = $AllResults
                Raw         = $Raw
            }

            Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            Invoke-DattoRMMRequest @InvokeParams

        }

    }

    end {}

}
#EndRegion '.\Public\Filter\Get-DattoRMMFilter.ps1' 135
#Region '.\Public\Job\Get-DattoRMMJob.ps1' -1

function Get-DattoRMMJob {
<#
    .SYNOPSIS
        Fetches data of the job identified by the given job Uid / Fetches components of the job identified by the given job Uid

    .DESCRIPTION
        Parameter set [ ByJobUid ] - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid} endpoint (Fetches data of the job identified by the given job Uid)

        Parameter set [ Component ] (-Component) - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

    .PARAMETER JobUid
        The UID of the job

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Component
        Uses the GET /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/job/{jobUid} endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component

        Returns the result of the /v2/job/{jobUid}/components endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/job/{jobUid}/components endpoint

    .EXAMPLE
        Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -AllResults

        Returns every item from the /v2/job/{jobUid}/components endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/job/{jobUid}
        Endpoint : GET /v2/job/{jobUid}/components

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJob.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByJobUid')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByJobUid')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Component')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$JobUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $true, ParameterSetName = 'Component')]
        [switch]$Component,

        [Parameter(Mandatory = $false, ParameterSetName = 'Component')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByJobUid' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'Component'
            }
            'Component' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/components"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'Component'
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Job\Get-DattoRMMJob.ps1' 122
#Region '.\Public\Job\Get-DattoRMMJobResult.ps1' -1

function Get-DattoRMMJobResult {
<#
    .SYNOPSIS
        Fetches job results of the job identified by the job Uid for device identified by the device Uid / Fetches data of the job's StdErr identified by the given job Uid and device Uid / Fetches data of the job's StdOut identified by the given job Uid and device Uid

    .DESCRIPTION
        Parameter set [ Result ] - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid} endpoint (Fetches job results of the job identified by the job Uid for device identified by the device Uid)

        Parameter set [ StdErr ] (-StdErr) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

        Parameter set [ StdOut ] (-StdOut) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

    .PARAMETER JobUid
        The UID of the job

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER StdErr
        Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

    .PARAMETER StdOut
        Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid} endpoint

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdErr

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint

    .EXAMPLE
        Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdOut

        Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint

    .NOTES
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stderr
        Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stdout

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJobResult.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Result')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Result')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdErr')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdOut')]
        [ValidateNotNullOrEmpty()]
        [string]$JobUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Result')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdErr')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'StdOut')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'StdErr')]
        [switch]$StdErr,

        [Parameter(Mandatory = $true, ParameterSetName = 'StdOut')]
        [switch]$StdOut,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'Result' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
            }
            'StdErr' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))/stderr"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
            }
            'StdOut' {
                $ResourceUri = "/v2/job/$([System.Uri]::EscapeDataString($JobUid))/results/$([System.Uri]::EscapeDataString($DeviceUid))/stdout"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'JobUid', 'DeviceUid', 'StdErr', 'StdOut'
            }
        }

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
#EndRegion '.\Public\Job\Get-DattoRMMJobResult.ps1' 118
#Region '.\Public\Site\Get-DattoRMMSite.ps1' -1

function Get-DattoRMMSite {
<#
    .SYNOPSIS
        Fetches data of the site (including total number of devices) identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSite cmdlet invokes the GET method of the /v2/site/{siteUid} endpoint (Fetches data of the site (including total number of devices) identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSite -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid} endpoint

    .NOTES
        Endpoint : GET /v2/site/{siteUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSite.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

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
#EndRegion '.\Public\Site\Get-DattoRMMSite.ps1' 68
#Region '.\Public\Site\Get-DattoRMMSiteAlert.ps1' -1

function Get-DattoRMMSiteAlert {
<#
    .SYNOPSIS
        Fetches the open alerts of the site identified by the given site Uid / Fetches the resolved alerts of the site identified by the given site Uid

    .DESCRIPTION
        -AlertType Open - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/open endpoint (Fetches the open alerts of the site identified by the given site Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

        -AlertType Resolved - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/resolved endpoint (Fetches the resolved alerts of the site identified by the given site Uid)

        If the muted parameter is not provided, both muted and umuted alerts will be queried.

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER Muted
        Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

    .PARAMETER AlertType
        Defines which alerts are returned

        Open = GET /v2/site/{siteUid}/alerts/open
        Resolved = GET /v2/site/{siteUid}/alerts/resolved
        All = every endpoint above, the results are returned one after the other

        Default value: Open

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/open endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/alerts/open endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved

        Returns the result of the /v2/site/{siteUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/resolved endpoint

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -AllResults

        Returns every item from the /v2/site/{siteUid}/alerts/resolved endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType All

        Returns the results of every endpoint of the function, one after the other

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/alerts/open
        Endpoint : GET /v2/site/{siteUid}/alerts/resolved

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$Muted,

        [Parameter(Mandatory = $false)]
        [ValidateSet('All', 'Open', 'Resolved')]
        [string]$AlertType = 'Open',

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUris = switch ($AlertType) {
            'All' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/open", "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/resolved" }
            'Open' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/open" }
            'Resolved' { "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/alerts/resolved" }
        }
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'AlertType'

        foreach ($ResourceUri in $ResourceUris) {

            $InvokeParams = @{
                Method      = 'GET'
                ResourceURI = $ResourceUri
                UriFilter   = $UriParameters
                AllResults  = $AllResults
                Raw         = $Raw
            }

            Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            Invoke-DattoRMMRequest @InvokeParams

        }

    }

    end {}

}
#EndRegion '.\Public\Site\Get-DattoRMMSiteAlert.ps1' 153
#Region '.\Public\Site\Get-DattoRMMSiteDevice.ps1' -1

function Get-DattoRMMSiteDevice {
<#
    .SYNOPSIS
        Fetches the devices records of the site identified by the given site Uid / Fetches the shortened devices records with network interface information of the site identified by the given site Uid

    .DESCRIPTION
        Parameter set [ Device ] - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices endpoint (Fetches the devices records of the site identified by the given site Uid)

        Parameter set [ NetworkInterface ] (-NetworkInterface) - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER FilterId
        Returns only the devices that match the defined device filter

    .PARAMETER NetworkInterface
        Uses the GET /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/devices endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/devices endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface

        Returns the result of the /v2/site/{siteUid}/devices/network-interface endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices/network-interface endpoint

    .EXAMPLE
        Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -AllResults

        Returns every item from the /v2/site/{siteUid}/devices/network-interface endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/devices
        Endpoint : GET /v2/site/{siteUid}/devices/network-interface

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Device')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'NetworkInterface')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [int64]$FilterId,

        [Parameter(Mandatory = $true, ParameterSetName = 'NetworkInterface')]
        [switch]$NetworkInterface,

        [Parameter(Mandatory = $false, ParameterSetName = 'Device')]
        [Parameter(Mandatory = $false, ParameterSetName = 'NetworkInterface')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'Device' {
                $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/devices"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'NetworkInterface'
            }
            'NetworkInterface' {
                $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/devices/network-interface"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'NetworkInterface'
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Site\Get-DattoRMMSiteDevice.ps1' 141
#Region '.\Public\Site\Get-DattoRMMSiteFilter.ps1' -1

function Get-DattoRMMSiteFilter {
<#
    .SYNOPSIS
        Fetches the site device filters (that the user can see with administrator role) of the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSiteFilter cmdlet invokes the GET method of the /v2/site/{siteUid}/filters endpoint (Fetches the site device filters (that the user can see with administrator role) of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteFilter -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/filters endpoint

    .EXAMPLE
        Get-DattoRMMSiteFilter -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/filters endpoint

    .EXAMPLE
        Get-DattoRMMSiteFilter -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/filters endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/filters

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteFilter.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/filters"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Site\Get-DattoRMMSiteFilter.ps1' 99
#Region '.\Public\Site\Get-DattoRMMSitePatch.ps1' -1

function Get-DattoRMMSitePatch {
<#
    .SYNOPSIS
        Fetches the patches of all devices in the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSitePatch cmdlet invokes the GET method of the /v2/site/{siteUid}/patches endpoint (Fetches the patches of all devices in the site identified by the given site Uid)

        Returns a paginated list of patches aggregated across the site's devices. When the optional installStatus parameter is omitted, a single patch may appear up to three times - once per bucket (INSTALLED/APPROVED_PENDING/NOT_APPROVED) it has devices in, each with its own totalDevices count.

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER InstallStatus
        Returns only the patches with the defined install status

        Allowed values:
        'INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/patches endpoint

    .EXAMPLE
        Get-DattoRMMSitePatch -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/patches endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/patches

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSitePatch.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [ValidateSet('INSTALLED', 'APPROVED_PENDING', 'NOT_APPROVED')]
        [string]$InstallStatus,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/patches"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Site\Get-DattoRMMSitePatch.ps1' 111
#Region '.\Public\Site\Get-DattoRMMSiteSetting.ps1' -1

function Get-DattoRMMSiteSetting {
<#
    .SYNOPSIS
        Fetches settings of the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSiteSetting cmdlet invokes the GET method of the /v2/site/{siteUid}/settings endpoint (Fetches settings of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteSetting -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/settings endpoint

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/settings

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteSetting.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/settings"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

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
#EndRegion '.\Public\Site\Get-DattoRMMSiteSetting.ps1' 68
#Region '.\Public\Site\Get-DattoRMMSiteVariable.ps1' -1

function Get-DattoRMMSiteVariable {
<#
    .SYNOPSIS
        Fetches the variables of the site identified by the given site Uid

    .DESCRIPTION
        The Get-DattoRMMSiteVariable cmdlet invokes the GET method of the /v2/site/{siteUid}/variables endpoint (Fetches the variables of the site identified by the given site Uid)

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

    .PARAMETER Max
        Defines the number of items to return with each page, by default the maximum page size of the account is used

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v2/site/{siteUid}/variables endpoint

    .EXAMPLE
        Get-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10

        Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/variables endpoint

    .EXAMPLE
        Get-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults

        Returns every item from the /v2/site/{siteUid}/variables endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/site/{siteUid}/variables

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteVariable.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Max,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/variables"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Site\Get-DattoRMMSiteVariable.ps1' 99
#Region '.\Public\Site\New-DattoRMMSite.ps1' -1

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
#EndRegion '.\Public\Site\New-DattoRMMSite.ps1' 135
#Region '.\Public\Site\New-DattoRMMSiteVariable.ps1' -1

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
#EndRegion '.\Public\Site\New-DattoRMMSiteVariable.ps1' 114
#Region '.\Public\Site\Remove-DattoRMMSiteProxy.ps1' -1

function Remove-DattoRMMSiteProxy {
<#
    .SYNOPSIS
        Deletes site proxy settings for the site identified by the given site Uid

    .DESCRIPTION
        The Remove-DattoRMMSiteProxy cmdlet invokes the DELETE method of the /v2/site/{siteUid}/settings/proxy endpoint (Deletes site proxy settings for the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Remove-DattoRMMSiteProxy -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the DELETE request to the /v2/site/{siteUid}/settings/proxy endpoint without sending it

    .NOTES
        Endpoint : DELETE /v2/site/{siteUid}/settings/proxy

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Remove-DattoRMMSiteProxy.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/settings/proxy"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid'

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
#EndRegion '.\Public\Site\Remove-DattoRMMSiteProxy.ps1' 72
#Region '.\Public\Site\Remove-DattoRMMSiteVariable.ps1' -1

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
#EndRegion '.\Public\Site\Remove-DattoRMMSiteVariable.ps1' 78
#Region '.\Public\Site\Set-DattoRMMSite.ps1' -1

function Set-DattoRMMSite {
<#
    .SYNOPSIS
        Updates the site identified by the given site Uid

    .DESCRIPTION
        The Set-DattoRMMSite cmdlet invokes the POST method of the /v2/site/{siteUid} endpoint (Updates the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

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

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMSite -SiteUid '00000000-0000-0000-0000-000000000000' -Name 'Example' -WhatIf

        Shows the POST request to the /v2/site/{siteUid} endpoint without sending it

    .EXAMPLE
        Set-DattoRMMSite -SiteUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/site/{siteUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Set-DattoRMMSite.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'Name', 'Description', 'Notes', 'OnDemand', 'SplashtopAutoInstall', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Name')) { $HasData = $true; $RequestData['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Description')) { $HasData = $true; $RequestData['description'] = $Description }
            if ($PSBoundParameters.ContainsKey('Notes')) { $HasData = $true; $RequestData['notes'] = $Notes }
            if ($PSBoundParameters.ContainsKey('OnDemand')) { $HasData = $true; $RequestData['onDemand'] = $OnDemand.IsPresent }
            if ($PSBoundParameters.ContainsKey('SplashtopAutoInstall')) { $HasData = $true; $RequestData['splashtopAutoInstall'] = $SplashtopAutoInstall.IsPresent }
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
#EndRegion '.\Public\Site\Set-DattoRMMSite.ps1' 130
#Region '.\Public\Site\Set-DattoRMMSiteProxy.ps1' -1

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
#EndRegion '.\Public\Site\Set-DattoRMMSiteProxy.ps1' 133
#Region '.\Public\Site\Set-DattoRMMSiteVariable.ps1' -1

function Set-DattoRMMSiteVariable {
<#
    .SYNOPSIS
        Updates the site variable identified by the given site Uid and variable Id

    .DESCRIPTION
        The Set-DattoRMMSiteVariable cmdlet invokes the POST method of the /v2/site/{siteUid}/variable/{variableId} endpoint (Updates the site variable identified by the given site Uid and variable Id)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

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
        Set-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -VariableId 12345 -WhatIf

        Shows the POST request to the /v2/site/{siteUid}/variable/{variableId} endpoint without sending it

    .EXAMPLE
        Set-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -VariableId 12345 -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/site/{siteUid}/variable/{variableId}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Set-DattoRMMSiteVariable.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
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

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))/variable/$([System.Uri]::EscapeDataString($VariableId))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'VariableId', 'Name', 'Value', 'Data'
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
#EndRegion '.\Public\Site\Set-DattoRMMSiteVariable.ps1' 114
#Region '.\Public\System\Get-DattoRMMSystem.ps1' -1

function Get-DattoRMMSystem {
<#
    .SYNOPSIS
        Fetches the system status (start date, status and version) / Fetches the pagination configurations / Fetches the request rate status for the authenticated user's account

    .DESCRIPTION
        Parameter set [ Status ] (-Status) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/status endpoint (Fetches the system status (start date, status and version))

        An API access token is not necessary.

        Parameter set [ Pagination ] (-Pagination) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/pagination endpoint (Fetches the pagination configurations)

        Parameter set [ RequestRate ] (-RequestRate) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

    .PARAMETER Status
        Uses the GET /v2/system/status endpoint (Fetches the system status (start date, status and version))

        This is the default, the switch is optional

    .PARAMETER Pagination
        Uses the GET /v2/system/pagination endpoint (Fetches the pagination configurations)

    .PARAMETER RequestRate
        Uses the GET /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMSystem

        Returns the result of the /v2/system/status endpoint

    .EXAMPLE
        Get-DattoRMMSystem -Pagination

        Returns the result of the /v2/system/pagination endpoint

    .EXAMPLE
        Get-DattoRMMSystem -RequestRate

        Returns the result of the /v2/system/request_rate endpoint

    .NOTES
        Endpoint : GET /v2/system/status
        Endpoint : GET /v2/system/pagination
        Endpoint : GET /v2/system/request_rate

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/System/Get-DattoRMMSystem.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Status')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Status')]
        [switch]$Status,

        [Parameter(Mandatory = $true, ParameterSetName = 'Pagination')]
        [switch]$Pagination,

        [Parameter(Mandatory = $true, ParameterSetName = 'RequestRate')]
        [switch]$RequestRate,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'Status' {
                $ResourceUri = "/v2/system/status"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
            'Pagination' {
                $ResourceUri = "/v2/system/pagination"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
            'RequestRate' {
                $ResourceUri = "/v2/system/request_rate"
                $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'Status', 'Pagination', 'RequestRate'
            }
        }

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
#EndRegion '.\Public\System\Get-DattoRMMSystem.ps1' 110
#Region '.\Public\User\Reset-DattoRMMUserApiKey.ps1' -1

function Reset-DattoRMMUserApiKey {
<#
    .SYNOPSIS
        Resets the authenticated user's API access and secret keys

    .DESCRIPTION
        The Reset-DattoRMMUserApiKey cmdlet invokes the POST method of the /v2/user/resetApiKeys endpoint (Resets the authenticated user's API access and secret keys)

        The current API keys stop working immediately. The new keys are returned & must be added with Add-DattoRMMAPIKey before any other request can be made

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Reset-DattoRMMUserApiKey -WhatIf

        Shows the POST request to the /v2/user/resetApiKeys endpoint without sending it

    .NOTES
        Endpoint : POST /v2/user/resetApiKeys

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/User/Reset-DattoRMMUserApiKey.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v2/user/resetApiKeys"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\User\Reset-DattoRMMUserApiKey.ps1' 66

