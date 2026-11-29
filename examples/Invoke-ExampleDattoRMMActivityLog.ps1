<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ExampleDattoRMMActivityLog.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Returns the Datto RMM activity logs of the last days

.DESCRIPTION
    The Invoke-ExampleDattoRMMActivityLog script returns the device or user activity logs of
    the last days & a count of the activities by category & action

    Every request is a read-only GET request

    The base URI & API keys can be defined with the parameters, the Add-DattoRMMBaseURI &
    Add-DattoRMMAPIKey cmdlets, a saved configuration (Export-DattoRMMModuleSettings), or the
    DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables

.PARAMETER BaseUri
    The API (or web portal) url of the Datto RMM platform, such as https://zinfandel-api.centrastage.net

.PARAMETER ApiKey
    The Datto RMM API key

.PARAMETER ApiSecretKey
    The Datto RMM API secret key as a SecureString

.PARAMETER Days
    The number of days to return the activity logs of

    Default value: 1

.PARAMETER Entity
    The type of activity logs to return

    Allowed values: 'device', 'user'

    Default value: device

.PARAMETER Size
    The number of activity logs to return

    Default value: 50

.EXAMPLE
    .\Invoke-ExampleDattoRMMActivityLog.ps1

    Returns the device activity logs of the last day

.EXAMPLE
    .\Invoke-ExampleDattoRMMActivityLog.ps1 -Days 7 -Entity user -Size 100 -Verbose

    Returns the last 100 user activity logs of the last 7 days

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
        [securestring]$ApiSecretKey,

        [Parameter()]
        [ValidateRange(1, 365)]
        [int]$Days = 1,

        [Parameter()]
        [ValidateSet('device', 'user')]
        [string]$Entity = 'device',

        [Parameter()]
        [ValidateRange(1, 1000)]
        [int]$Size = 50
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

    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Getting the activity logs"

#Region     [ Example Code ]

    # The dates are converted to UTC by the module
    $Params = @{
        From        = (Get-Date).AddDays(-$Days)
        Until       = Get-Date
        Entities    = $Entity
        Order       = 'desc'
        Size        = $Size
    }

    $Activities = @(Get-DattoRMMActivityLog @Params)

    $Activities | Group-Object -Property category, action | Sort-Object -Property Count -Descending | ForEach-Object {
        Write-Verbose "[ $($_.Count) ] $($_.Name)"
    }

#EndRegion  [ Example Code ]

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Done, found [ $($Activities.Count) ] activities"

    $Activities

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
