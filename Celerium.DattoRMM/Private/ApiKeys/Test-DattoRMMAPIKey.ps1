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
