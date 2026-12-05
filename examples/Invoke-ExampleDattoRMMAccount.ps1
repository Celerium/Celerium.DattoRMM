<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ExampleDattoRMMAccount.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Returns a summary of a Datto RMM account

.DESCRIPTION
    The Invoke-ExampleDattoRMMAccount script returns a summary of a Datto RMM account, such as the
    number of sites, devices, users, components, variables, & open alerts

    Every request is a read-only GET request. The 1.x version of this script, which also created &
    updated account variables, is kept in the Legacy folder

    The base URI & API keys can be defined with the parameters, the Add-DattoRMMBaseURI &
    Add-DattoRMMAPIKey cmdlets, a saved configuration (Export-DattoRMMModuleSettings), or the
    DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables

.PARAMETER BaseUri
    The API (or web portal) url of the Datto RMM platform, such as https://zinfandel-api.centrastage.net

.PARAMETER ApiKey
    The Datto RMM API key

.PARAMETER ApiSecretKey
    The Datto RMM API secret key as a SecureString

.EXAMPLE
    .\Invoke-ExampleDattoRMMAccount.ps1

    Returns a summary of the account using the base URI & API keys that are already defined

.EXAMPLE
    .\Invoke-ExampleDattoRMMAccount.ps1 -BaseUri 'https://zinfandel-api.centrastage.net' -ApiKey '12345' -ApiSecretKey (Read-Host -AsSecureString) -Verbose

    Returns a summary of the account with the defined base URI & API keys

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://github.com/Celerium/Celerium.DattoRMM

#>

#Requires -Version 5.1
<# #Requires -Modules @{ ModuleName='Celerium.DattoRMM'; ModuleVersion='2.0.0' } #>

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$BaseUri,

        [Parameter()]
        [string]$ApiKey,

        [Parameter()]
        [securestring]$ApiSecretKey
    )

#EndRegion  [ Parameters ]

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/2) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    Import-Module Celerium.DattoRMM -MinimumVersion 2.0.0 -Verbose:$false

    try {

        if ($BaseUri) { Add-DattoRMMBaseURI -BaseUri $BaseUri }
        if ($ApiKey -and $ApiSecretKey) { Add-DattoRMMAPIKey -ApiKey $ApiKey -ApiSecretKeySecureString $ApiSecretKey }

        if (-not (Get-DattoRMMBaseURI -WarningAction SilentlyContinue) -or -not (Get-DattoRMMAPIKey -WarningAction SilentlyContinue)) {
            throw "The Datto RMM base uri or API keys are not set. Run Add-DattoRMMBaseURI & Add-DattoRMMAPIKey to set them"
        }

    }
    catch {
        Write-Error $_
        exit 1
    }

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Getting the account data"

#Region     [ Example Code ]

    $Account = Get-DattoRMMAccount

    # The page details (totalCount) of a page with one item are enough to count the items of an endpoint
    $Summary = [PSCustomObject]@{
        AccountName     = $Account.name
        AccountUid      = $Account.uid
        Devices         = (Get-DattoRMMAccountDevice -Max 1 -Raw).pageDetails.totalCount
        Sites           = (Get-DattoRMMAccountSite -Max 1 -Raw).pageDetails.totalCount
        Users           = (Get-DattoRMMAccountUser -Max 1 -Raw).pageDetails.totalCount
        Components      = (Get-DattoRMMAccountComponent -Max 1 -Raw).pageDetails.totalCount
        Variables       = (Get-DattoRMMAccountVariable -Max 1 -Raw).pageDetails.totalCount
        OpenAlerts      = (Get-DattoRMMAccountAlert -AlertType Open -Max 1 -Raw).pageDetails.totalCount
    }

#EndRegion  [ Example Code ]

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Done"

    $Summary

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
