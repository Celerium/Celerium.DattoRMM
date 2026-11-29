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
