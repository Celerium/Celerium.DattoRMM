<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-DeviceInventoryExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Creates an inventory of the devices of every Datto RMM site

.DESCRIPTION
    The Invoke-DeviceInventoryExample script creates an inventory of the devices of every Datto RMM
    site (or of one site) with the online status, operating system, last seen date, patch status, &
    the number of open alerts of each site

    Every request is a read-only GET request. Datto RMM has strict rate limits, use -SiteUid to limit
    the number of requests on large accounts

    The base URI & API keys can be defined with the parameters, the Add-DattoRMMBaseURI &
    Add-DattoRMMAPIKey cmdlets, a saved configuration (Export-DattoRMMModuleSettings), or the
    DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables

.PARAMETER BaseUri
    The API (or web portal) url of the Datto RMM platform, such as https://zinfandel-api.centrastage.net

.PARAMETER ApiKey
    The Datto RMM API key

.PARAMETER ApiSecretKey
    The Datto RMM API secret key as a SecureString

.PARAMETER SiteUid
    Only creates an inventory of the defined site

.PARAMETER Path
    Saves the inventory to the defined CSV file

.EXAMPLE
    .\Invoke-DeviceInventoryExample.ps1

    Returns an inventory of the devices of every site using the base URI & API keys that are already defined

.EXAMPLE
    .\Invoke-DeviceInventoryExample.ps1 -SiteUid '00000000-0000-0000-0000-000000000000' -Path .\DeviceInventory.csv -Verbose

    Returns an inventory of the devices of one site & saves it to a CSV file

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
        [string]$SiteUid,

        [Parameter()]
        [string]$Path
    )

#EndRegion  [ Parameters ]

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/3) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    Import-Module Celerium.DattoRMM -MinimumVersion 2.0.0 -Verbose:$false

    try {

        if ($BaseUri) { Add-DattoRMMBaseURI -BaseUri $BaseUri }
        if ($ApiKey -and $ApiSecretKey) { Add-DattoRMMAPIKey -ApiKey $ApiKey -ApiSecretKeySecureString $ApiSecretKey }

        if ((Test-DattoRMMAPIKey -ErrorAction Stop).StatusCode -ne 200) {
            throw "The Datto RMM base uri or API keys are not correct. Run Add-DattoRMMBaseURI & Add-DattoRMMAPIKey to set them"
        }

    }
    catch {
        Write-Error $_
        exit 1
    }

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting sites"

#Region     [ Sites ]

    $Sites = if ($SiteUid) { @(Get-DattoRMMSite -SiteUid $SiteUid) }
             else { @(Get-DattoRMMAccountSite -AllResults) }

#EndRegion  [ Sites ]

    Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Building the inventory of [ $($Sites.Count) ] sites"

#Region     [ Inventory ]

    $Inventory = foreach ($Site in $Sites) {

        $Devices    = @(Get-DattoRMMSiteDevice -SiteUid $Site.uid -AllResults)
        $OpenAlerts = (Get-DattoRMMSiteAlert -SiteUid $Site.uid -AlertType Open -Max 1 -Raw).pageDetails.totalCount

        foreach ($Device in $Devices) {
            [PSCustomObject]@{
                Site            = $Site.name
                SiteOpenAlerts  = $OpenAlerts
                Hostname        = $Device.hostname
                DeviceType      = $Device.deviceType.category
                OperatingSystem = $Device.operatingSystem
                Online          = $Device.online
                LastSeen        = $Device.lastSeen
                PatchStatus     = $Device.patchManagement.patchStatus
                RebootRequired  = $Device.rebootRequired
                DeviceUid       = $Device.uid
            }
        }

    }

#EndRegion  [ Inventory ]

    Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Done, found [ $(@($Inventory).Count) ] devices"

#Region     [ Output ]

    if ($Path) { $Inventory | Export-Csv -Path $Path -NoTypeInformation }

    $Inventory

#EndRegion  [ Output ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
