---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c1238a55-dc4c-4069-93b5-bab2d3690076
Module Name: Celerium.DattoRMM
PlatyPS schema version: 2024-05-01
title: Celerium.DattoRMM Module
parent: Home
---

# Celerium.DattoRMM Module

## Description

This module provides a PowerShell wrapper for the Datto RMM REST API (v2). Every endpoint of the Datto RMM OpenAPI spec has a function (sites, devices, alerts, audits, jobs, variables, filters, activity logs, & system status). The API key & secret key are exchanged for an OAuth bearer token that is cached & refreshed automatically. Read (GET) requests work as normal. Write (PUT, POST, DELETE) functions support -WhatIf & ask for confirmation before a request is sent

## Celerium.DattoRMM

### [Add-DattoRMMAPIKey](site/Internal/Add-DattoRMMAPIKey.md)

Sets the API key & secret key used to authenticate all API calls

### [Add-DattoRMMBaseURI](site/Internal/Add-DattoRMMBaseURI.md)

Sets the base URI for the Datto RMM API connection

### [ConvertTo-DattoRMMQueryString](site/Internal/ConvertTo-DattoRMMQueryString.md)

Converts uri filter parameters into a query string

### [Export-DattoRMMModuleSettings](site/Internal/Export-DattoRMMModuleSettings.md)

Exports the DattoRMM BaseURI, API, & JSON configuration information to file

### [Get-DattoRMMAccessToken](site/Internal/Get-DattoRMMAccessToken.md)

Gets the cached Datto RMM access token

### [Get-DattoRMMAccount](site/Account/Get-DattoRMMAccount.md)

Fetches the authenticated user's account data

### [Get-DattoRMMAccountAlert](site/Account/Get-DattoRMMAccountAlert.md)

Fetches open alerts of the authenticated user's account / Fetches resolved alerts of the authenticated user's account

### [Get-DattoRMMAccountComponent](site/Account/Get-DattoRMMAccountComponent.md)

Fetches the components records of the authenticated user's account

### [Get-DattoRMMAccountDevice](site/Account/Get-DattoRMMAccountDevice.md)

Fetches the devices of the authenticated user's account

### [Get-DattoRMMAccountDnetSiteMapping](site/Account/Get-DattoRMMAccountDnetSiteMapping.md)

Fetches the sites records with its mapped dnet network id for the authenticated user's account

### [Get-DattoRMMAccountSite](site/Account/Get-DattoRMMAccountSite.md)

Fetches the site records of the authenticated user's account

### [Get-DattoRMMAccountUser](site/Account/Get-DattoRMMAccountUser.md)

Fetches the authentication users records of the authenticated user's account

### [Get-DattoRMMAccountVariable](site/Account/Get-DattoRMMAccountVariable.md)

Fetches the account variables

### [Get-DattoRMMActivityLog](site/ActivityLogs/Get-DattoRMMActivityLog.md)

Fetches the activity logs

### [Get-DattoRMMAlert](site/Alert/Get-DattoRMMAlert.md)

Fetches data of the alert identified by the given alert Uid

### [Get-DattoRMMAPIKey](site/Internal/Get-DattoRMMAPIKey.md)

Gets the Datto RMM API key & secret key

### [Get-DattoRMMAuditDevice](site/Audit/Get-DattoRMMAuditDevice.md)

Fetches audit data of the generic device identified the given device Uid / Fetches audited software of the generic device identified the given device Uid / Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX

### [Get-DattoRMMAuditESXI](site/Audit/Get-DattoRMMAuditESXI.md)

Fetches audit data of the ESXi host identified the given device Uid

### [Get-DattoRMMAuditPrint](site/Audit/Get-DattoRMMAuditPrint.md)

Fetches audit data of the printer identified the given device Uid

### [Get-DattoRMMBaseURI](site/Internal/Get-DattoRMMBaseURI.md)

Shows the Datto RMM base URI

### [Get-DattoRMMDevice](site/Device/Get-DattoRMMDevice.md)

Fetches data of the device identified by the given device Uid / Fetches data of the device identified by the given device Id / Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX

### [Get-DattoRMMDeviceAlert](site/Device/Get-DattoRMMDeviceAlert.md)

Fetches the open alerts of the device identified by the given device Uid / Fetches the resolved alerts of the device identified by the given device Uid

### [Get-DattoRMMDevicePatch](site/Device/Get-DattoRMMDevicePatch.md)

Fetches the patches of the device identified by the given device Uid

### [Get-DattoRMMDevicePatchPolicy](site/Device/Get-DattoRMMDevicePatchPolicy.md)

Fetches the patch-management policies of the device identified by the given device Uid

### [Get-DattoRMMFilter](site/Filter/Get-DattoRMMFilter.md)

Fetches the default device filters / Fetches the custom device filters for the user (using administrator role)

### [Get-DattoRMMJob](site/Job/Get-DattoRMMJob.md)

Fetches data of the job identified by the given job Uid / Fetches components of the job identified by the given job Uid

### [Get-DattoRMMJobResult](site/Job/Get-DattoRMMJobResult.md)

Fetches job results of the job identified by the job Uid for device identified by the device Uid / Fetches data of the job's StdErr identified by the given job Uid and device Uid / Fetches data of the job's StdOut identified by the given job Uid and device Uid

### [Get-DattoRMMModuleSettings](site/Internal/Get-DattoRMMModuleSettings.md)

Gets the saved DattoRMM configuration settings

### [Get-DattoRMMSite](site/Site/Get-DattoRMMSite.md)

Fetches data of the site (including total number of devices) identified by the given site Uid

### [Get-DattoRMMSiteAlert](site/Site/Get-DattoRMMSiteAlert.md)

Fetches the open alerts of the site identified by the given site Uid / Fetches the resolved alerts of the site identified by the given site Uid

### [Get-DattoRMMSiteDevice](site/Site/Get-DattoRMMSiteDevice.md)

Fetches the devices records of the site identified by the given site Uid / Fetches the shortened devices records with network interface information of the site identified by the given site Uid

### [Get-DattoRMMSiteFilter](site/Site/Get-DattoRMMSiteFilter.md)

Fetches the site device filters (that the user can see with administrator role) of the site identified by the given site Uid

### [Get-DattoRMMSitePatch](site/Site/Get-DattoRMMSitePatch.md)

Fetches the patches of all devices in the site identified by the given site Uid

### [Get-DattoRMMSiteSetting](site/Site/Get-DattoRMMSiteSetting.md)

Fetches settings of the site identified by the given site Uid

### [Get-DattoRMMSiteVariable](site/Site/Get-DattoRMMSiteVariable.md)

Fetches the variables of the site identified by the given site Uid

### [Get-DattoRMMSystem](site/System/Get-DattoRMMSystem.md)

Fetches the system status (start date, status and version) / Fetches the pagination configurations / Fetches the request rate status for the authenticated user's account

### [Get-DattoRMMUriParameter](site/Internal/Get-DattoRMMUriParameter.md)

Gets the query string parameters from a public function

### [Import-DattoRMMModuleSettings](site/Internal/Import-DattoRMMModuleSettings.md)

Imports the DattoRMM BaseURI, API, & JSON configuration information to the current session

### [Invoke-DattoRMMRequest](site/Internal/Invoke-DattoRMMRequest.md)

Makes an API request to the Datto RMM API

### [Move-DattoRMMDevice](site/Device/Move-DattoRMMDevice.md)

Moves a device from one site to another site

### [New-DattoRMMAccountVariable](site/Account/New-DattoRMMAccountVariable.md)

Creates an account variable

### [New-DattoRMMDeviceJob](site/Device/New-DattoRMMDeviceJob.md)

Creates a quick job on the device identified by the given device Uid

### [New-DattoRMMDevicePatchNow](site/Device/New-DattoRMMDevicePatchNow.md)

Execute Patch Now action against selected Patch Management Policy on the device identified by given device Uid

### [New-DattoRMMSite](site/Site/New-DattoRMMSite.md)

Creates a new site in the authenticated user's account

### [New-DattoRMMSiteVariable](site/Site/New-DattoRMMSiteVariable.md)

Creates a site variable in the site identified by the given site Uid

### [Remove-DattoRMMAccountVariable](site/Account/Remove-DattoRMMAccountVariable.md)

Deletes the account variable identified by the given variable Id

### [Remove-DattoRMMAPIKey](site/Internal/Remove-DattoRMMAPIKey.md)

Removes the API key, secret key, & access token from the global variables

### [Remove-DattoRMMBaseURI](site/Internal/Remove-DattoRMMBaseURI.md)

Removes the Datto RMM base URI global variable

### [Remove-DattoRMMModuleSettings](site/Internal/Remove-DattoRMMModuleSettings.md)

Removes the stored DattoRMM configuration folder

### [Remove-DattoRMMSiteProxy](site/Site/Remove-DattoRMMSiteProxy.md)

Deletes site proxy settings for the site identified by the given site Uid

### [Remove-DattoRMMSiteVariable](site/Site/Remove-DattoRMMSiteVariable.md)

Deletes the site variable identified by the given site Uid and variable Id

### [Request-DattoRMMAccessToken](site/Internal/Request-DattoRMMAccessToken.md)

Requests an OAuth access token from the Datto RMM API

### [Reset-DattoRMMUserApiKey](site/User/Reset-DattoRMMUserApiKey.md)

Resets the authenticated user's API access and secret keys

### [Set-DattoRMMAccountVariable](site/Account/Set-DattoRMMAccountVariable.md)

Updates the account variable identified by the given variable Id

### [Set-DattoRMMAlert](site/Alert/Set-DattoRMMAlert.md)

Resolves the alert identified by the given alert Uid / Alerts can no longer be muted, as of the 8.9.0 release / Alerts can no longer be un-muted, as of the 8.9.0 release

### [Set-DattoRMMDeviceUDF](site/Device/Set-DattoRMMDeviceUDF.md)

Sets the user defined fields of a device identified by the given device Uid

### [Set-DattoRMMDeviceWarranty](site/Device/Set-DattoRMMDeviceWarranty.md)

Sets the warranty of a device identified by the given device Uid

### [Set-DattoRMMSite](site/Site/Set-DattoRMMSite.md)

Updates the site identified by the given site Uid

### [Set-DattoRMMSiteProxy](site/Site/Set-DattoRMMSiteProxy.md)

Creates/updates the proxy settings for the site identified by the given site Uid

### [Set-DattoRMMSiteVariable](site/Site/Set-DattoRMMSiteVariable.md)

Updates the site variable identified by the given site Uid and variable Id

### [Test-DattoRMMAPIKey](site/Internal/Test-DattoRMMAPIKey.md)

Test the Datto RMM API keys
