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
