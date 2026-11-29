---
Module Name: Celerium.DattoRMM
online version: https://github.com/Celerium/Celerium.DattoRMM
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoRMM/refs/heads/main/.github/images/PoSHGallery_Celerium.DattoRMM.png" alt="Celerium.DattoRMM" width="200"></a>
  <br>
  Celerium.DattoRMM
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoRMM/refs/heads/main/.github/images/PoSHGitHub_Celerium.DattoRMM.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.DattoRMM" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.DattoRMM/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.DattoRMM/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>

## About The Project

The [Celerium.DattoRMM](https://www.powershellgallery.com/packages/Celerium.DattoRMM) PowerShell wrapper offers a way to read & (with safeguards) change data in the Datto RMM REST API (v2), which covers the account, sites, devices, audits, alerts, jobs, variables, filters, activity logs, & system status of Datto RMM. This module serves to abstract away the details of interacting with Datto's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives system administrators and PowerShell developers a convenient and familiar way of using Datto's API to create documentation scripts, automation, and integrations.

- :book: **Celerium.DattoRMM** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoRMM/)
- :book: Datto's REST API documentation can be found in the [Datto RMM API guide](https://rmm.datto.com/help/en/Content/2SETUP/APIv2.htm) & the [Swagger UI](https://zinfandel-api.centrastage.net/api/swagger-ui/index.html). The OpenAPI spec is published at `https://zinfandel-api.centrastage.net/api/v3/api-docs/Datto-RMM`

A function is generated for every endpoint in the Datto RMM OpenAPI spec ([DattoRMM-2.0.0.json](https://github.com/Celerium/Celerium.DattoRMM/blob/main/docs/DattoRMM-2.0.0.json)) and every endpoint is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.DattoRMM/blob/main/docs/endpoints.csv) file.

:warning: **Any function that is not a read-only `Get-` function can change data.** See [Write functions](#write-functions).

In order to maintain PowerShell best practices, only approved verbs are used and PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `DattoRMM` in an attempt to prevent naming problems. Datto RMM creates items with `PUT` & updates items with `POST`:

- GET -> `Get-DattoRMM*`
- PUT -> `New-DattoRMM*` (& `Move-DattoRMMDevice`)
- POST -> `Set-DattoRMM*` (& `Reset-DattoRMMUserApiKey`)
- DELETE -> `Remove-DattoRMM*`

For example, one might access the `/v2/account/sites` endpoint by running the following PowerShell command:

```posh
Get-DattoRMMAccountSite
```

- Some functions cover more than one endpoint. `Get-DattoRMMDevice -DeviceUid <uid>`, `-DeviceId <id>`, & `-MacAddress <mac>` use parameter sets, `Get-DattoRMMSystem -RequestRate` & `Get-DattoRMMJobResult -StdOut` use switches, & `Get-DattoRMMAccountAlert -AlertType Open|Resolved|All` uses the value of a parameter
- By default only the data of a response is returned, such as the sites of `/v2/account/sites`. Use `-Raw` to return the full response, including the `pageDetails`
- Paged endpoints have `-Page` (the first page is page 0) & `-Max` parameters and an `-AllResults` switch that requests every page for you
- Items can be piped by their `uid` property, such as `Get-DattoRMMAccountSite | Get-DattoRMMSiteVariable`

### Write functions

The `New-`, `Set-`, `Move-`, `Remove-`, & `Reset-` functions change data in Datto RMM. Use them with care on a production account:

- Every write function supports `-WhatIf`, which shows what would be sent without sending anything
- Every write function has a `ConfirmImpact` of `High`, so PowerShell asks for confirmation before the request is sent unless `-Confirm:$false` is used
- A write request is never retried automatically
- `New-DattoRMMDeviceJob` runs a component on a device & `Reset-DattoRMMUserApiKey` immediately invalidates the API keys you are using
- The unit tests, the live tests, & the examples never send a write request (the 1.x examples that write are kept in `examples/Legacy` & are clearly marked)

```posh
# Shows the request that would be sent, nothing is sent
New-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -Name 'Example' -Value '1' -Masked -WhatIf

# Every user defined field has a parameter, an empty value clears the field
Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Udf1 'Value' -Udf2 '' -WhatIf

# The whole request body can also be sent with -Data (or from the pipeline), as in 1.x
Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Data @{ udf1 = 'Value' } -WhatIf
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.DattoRMM) with the following command:

```posh
Install-Module -Name Celerium.DattoRMM
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.DattoRMM/blob/main/.github/workflows/ci.yml).
- :information_source: If PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.DattoRMM* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.DattoRMM** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoRMM/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.DattoRMM`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-DattoRMMAccountDevice
Get-Help Get-DattoRMMAccountDevice -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure your *API data* that is used to talk with the Datto RMM API.

1. Run `Add-DattoRMMBaseURI -DataCenter <platform>`
   - Datto RMM accounts are hosted on a platform: `Pinotage`, `Merlot`, `Concord`, `Vidal`, `Zinfandel`, or `Syrah`. The API URL of your account is shown in the Datto RMM web portal under *Setup > Global Settings > Access Control*
   - `Add-DattoRMMBaseURI -BaseUri https://zinfandel-api.centrastage.net` also works, as does the url of the web portal (`https://zinfandel.rmm.datto.com` is converted to the API url). Only `https` is supported
   <br>

2. Run `Add-DattoRMMAPIKey -ApiKey '12345'`
   - It will prompt you to enter your API secret key as a secure string, or use `Add-DattoRMMAPIKey -ApiKey '12345' -ApiSecretKey '123456789'`
   - Enable API access in *Setup > Global Settings > Access Control*, then create the API keys of an API user in *Setup > Users > (user) > API Keys*. Use a user with the minimum permissions that you need
   - The keys are exchanged for an OAuth access token (`/auth/oauth/token`) by the first API call. The token is cached & requested again automatically before it expires
   <br>

3. [**optional**] Run `Test-DattoRMMAPIKey`
   - Requests an access token & makes a single GET request to the `/v2/account` endpoint to validate the base uri & API keys
   <br>

4. [**optional**] Run `Export-DattoRMMModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.DattoRMM` that holds the *base uri* & *API key* information.
   - Next time you run `Import-Module -Name Celerium.DattoRMM`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your API secret key in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the secret keys are more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:DATTORMM_BASE_URI          = 'https://zinfandel-api.centrastage.net'
$env:DATTORMM_API_KEY           = 'your-api-key'
$env:DATTORMM_API_SECRET_KEY    = 'your-api-secret-key'
Import-Module -Name Celerium.DattoRMM
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API endpoint is as simple as running its `Get-DattoRMM*` function.

```posh
# Get the account & the first page of sites
Get-DattoRMMAccount
Get-DattoRMMAccountSite

# Get every device of the account, page by page
Get-DattoRMMAccountDevice -AllResults

# Get a site, its devices, & its open & resolved alerts
Get-DattoRMMSite        -SiteUid '00000000-0000-0000-0000-000000000000'
Get-DattoRMMSiteDevice  -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults
Get-DattoRMMSiteAlert   -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType All

# Get a device by uid, id, or MAC address & its audit data
Get-DattoRMMDevice      -DeviceUid '00000000-0000-0000-0000-000000000000'
Get-DattoRMMDevice      -MacAddress '001122334455'
Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software

# Get the page details & the data
(Get-DattoRMMAccountSite -Max 10 -Raw).pageDetails

# Activity logs of the last day & the request rate of the account
Get-DattoRMMActivityLog -From (Get-Date).AddDays(-1) -Entities device -Size 50
Get-DattoRMMSystem -RequestRate
```

- :warning: Datto RMM has strict [rate limits](https://rmm.datto.com/help/en/Content/2SETUP/APIv2.htm). Read requests that are rate limited (`429`) are retried with a delay, but keep `-AllResults` requests on large accounts to a minimum. `Get-DattoRMMSystem -RequestRate` shows the current usage
- The full list of endpoints & their functions is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.DattoRMM/blob/main/docs/endpoints.csv) file and on [Github Pages](https://celerium.github.io/Celerium.DattoRMM/).
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.DattoRMM/tree/main/examples) folder of this repository. They only use read-only requests.

### Supported functions

The module has **44** public functions in **10** categories that cover all **60** endpoints in the spec. **28** are read-only `Get-` functions & **16** are write functions.

|Category     |EndpointUri                                         |Method|Function                                                |
|-------------|----------------------------------------------------|------|--------------------------------------------------------|
|Account      |/v2/account                                         |GET   |Get-DattoRMMAccount                                     |
|Account      |/v2/account/alerts/open                             |GET   |Get-DattoRMMAccountAlert -AlertType Open                |
|Account      |/v2/account/alerts/resolved                         |GET   |Get-DattoRMMAccountAlert -AlertType Resolved            |
|Account      |/v2/account/components                              |GET   |Get-DattoRMMAccountComponent                            |
|Account      |/v2/account/devices                                 |GET   |Get-DattoRMMAccountDevice                               |
|Account      |/v2/account/dnet-site-mappings                      |GET   |Get-DattoRMMAccountDnetSiteMapping                      |
|Account      |/v2/account/sites                                   |GET   |Get-DattoRMMAccountSite                                 |
|Account      |/v2/account/users                                   |GET   |Get-DattoRMMAccountUser                                 |
|Account      |/v2/account/variable                                |PUT   |New-DattoRMMAccountVariable                             |
|Account      |/v2/account/variable/{variableId}                   |POST  |Set-DattoRMMAccountVariable                             |
|Account      |/v2/account/variable/{variableId}                   |DELETE|Remove-DattoRMMAccountVariable                          |
|Account      |/v2/account/variables                               |GET   |Get-DattoRMMAccountVariable                             |
|ActivityLogs |/v2/activity-logs                                   |GET   |Get-DattoRMMActivityLog                                 |
|Alert        |/v2/alert/{alertUid}                                |GET   |Get-DattoRMMAlert                                       |
|Alert        |/v2/alert/{alertUid}/mute                           |POST  |Set-DattoRMMAlert -Mute                                 |
|Alert        |/v2/alert/{alertUid}/resolve                        |POST  |Set-DattoRMMAlert (Resolve)                             |
|Alert        |/v2/alert/{alertUid}/unmute                         |POST  |Set-DattoRMMAlert -Unmute                               |
|Audit        |/v2/audit/device/macAddress/{macAddress}            |GET   |Get-DattoRMMAuditDevice (ByMacAddress)                  |
|Audit        |/v2/audit/device/{deviceUid}                        |GET   |Get-DattoRMMAuditDevice (ByDeviceUid)                   |
|Audit        |/v2/audit/device/{deviceUid}/software               |GET   |Get-DattoRMMAuditDevice -Software                       |
|Audit        |/v2/audit/esxihost/{deviceUid}                      |GET   |Get-DattoRMMAuditESXI                                   |
|Audit        |/v2/audit/printer/{deviceUid}                       |GET   |Get-DattoRMMAuditPrint                                  |
|Device       |/v2/device/id/{deviceId}                            |GET   |Get-DattoRMMDevice (ById)                               |
|Device       |/v2/device/macAddress/{macAddress}                  |GET   |Get-DattoRMMDevice (ByMacAddress)                       |
|Device       |/v2/device/{deviceUid}                              |GET   |Get-DattoRMMDevice (ByDeviceUid)                        |
|Device       |/v2/device/{deviceUid}/alerts/open                  |GET   |Get-DattoRMMDeviceAlert -AlertType Open                 |
|Device       |/v2/device/{deviceUid}/alerts/resolved              |GET   |Get-DattoRMMDeviceAlert -AlertType Resolved             |
|Device       |/v2/device/{deviceUid}/patches                      |GET   |Get-DattoRMMDevicePatch                                 |
|Device       |/v2/device/{deviceUid}/policies/patch-management    |GET   |Get-DattoRMMDevicePatchPolicy                           |
|Device       |/v2/device/{deviceUid}/quickjob                     |PUT   |New-DattoRMMDeviceJob                                   |
|Device       |/v2/device/{deviceUid}/site/{siteUid}               |PUT   |Move-DattoRMMDevice                                     |
|Device       |/v2/device/{deviceUid}/udf                          |POST  |Set-DattoRMMDeviceUDF                                   |
|Device       |/v2/device/{deviceUid}/warranty                     |POST  |Set-DattoRMMDeviceWarranty                              |
|Filter       |/v2/filter/custom-filters                           |GET   |Get-DattoRMMFilter -FilterType Custom                   |
|Filter       |/v2/filter/default-filters                          |GET   |Get-DattoRMMFilter -FilterType Default                  |
|Job          |/v2/job/{jobUid}                                    |GET   |Get-DattoRMMJob (ByJobUid)                              |
|Job          |/v2/job/{jobUid}/components                         |GET   |Get-DattoRMMJob -Component                              |
|Job          |/v2/job/{jobUid}/results/{deviceUid}                |GET   |Get-DattoRMMJobResult (Result)                          |
|Job          |/v2/job/{jobUid}/results/{deviceUid}/stderr         |GET   |Get-DattoRMMJobResult -StdErr                           |
|Job          |/v2/job/{jobUid}/results/{deviceUid}/stdout         |GET   |Get-DattoRMMJobResult -StdOut                           |
|Site         |/v2/site                                            |PUT   |New-DattoRMMSite                                        |
|Site         |/v2/site/{siteUid}                                  |GET   |Get-DattoRMMSite                                        |
|Site         |/v2/site/{siteUid}                                  |POST  |Set-DattoRMMSite                                        |
|Site         |/v2/site/{siteUid}/alerts/open                      |GET   |Get-DattoRMMSiteAlert -AlertType Open                   |
|Site         |/v2/site/{siteUid}/alerts/resolved                  |GET   |Get-DattoRMMSiteAlert -AlertType Resolved               |
|Site         |/v2/site/{siteUid}/devices                          |GET   |Get-DattoRMMSiteDevice (Device)                         |
|Site         |/v2/site/{siteUid}/devices/network-interface        |GET   |Get-DattoRMMSiteDevice -NetworkInterface                |
|Site         |/v2/site/{siteUid}/filters                          |GET   |Get-DattoRMMSiteFilter                                  |
|Site         |/v2/site/{siteUid}/patches                          |GET   |Get-DattoRMMSitePatch                                   |
|Site         |/v2/site/{siteUid}/settings                         |GET   |Get-DattoRMMSiteSetting                                 |
|Site         |/v2/site/{siteUid}/settings/proxy                   |POST  |Set-DattoRMMSiteProxy                                   |
|Site         |/v2/site/{siteUid}/settings/proxy                   |DELETE|Remove-DattoRMMSiteProxy                                |
|Site         |/v2/site/{siteUid}/variable                         |PUT   |New-DattoRMMSiteVariable                                |
|Site         |/v2/site/{siteUid}/variable/{variableId}            |POST  |Set-DattoRMMSiteVariable                                |
|Site         |/v2/site/{siteUid}/variable/{variableId}            |DELETE|Remove-DattoRMMSiteVariable                             |
|Site         |/v2/site/{siteUid}/variables                        |GET   |Get-DattoRMMSiteVariable                                |
|System       |/v2/system/pagination                               |GET   |Get-DattoRMMSystem -Pagination                          |
|System       |/v2/system/request_rate                             |GET   |Get-DattoRMMSystem -RequestRate                         |
|System       |/v2/system/status                                   |GET   |Get-DattoRMMSystem (Status)                             |
|User         |/v2/user/resetApiKeys                               |POST  |Reset-DattoRMMUserApiKey                                |

### Upgrading from 1.x

Version 2.0.0 generates every function from the OpenAPI spec. Every 1.x function name & most parameter names still work, but some behavior changed:

- Functions return the data of a response (such as the sites) instead of an object with `pageDetails` & `data` properties, so `(Get-DattoRMMAccountSite).data` becomes `Get-DattoRMMAccountSite`. Use `-Raw` for the full response (the data property has its API name, such as `sites` or `devices`)
- `-Max` no longer defaults to `250`, the API uses the maximum page size of the account when `-Max` is not used
- The base uri is stored without the API version (`https://<platform>-api.centrastage.net` & the `/api` path), each function adds `/v2`. A saved 1.x configuration (`/api/v2`) is converted when it is imported
- No access token is requested when the module is imported, the first API call requests it (`Import-DattoRMMModuleSettings -SkipRequestToken` is no longer needed but still accepted). The token is cached with the time it expires & requested again automatically
- `Set-DattoRMMDeviceUDF` keeps working as in 1.x: the `-udf1` ... parameters are now regular (not dynamic) parameters for every field of the spec (`-Udf1` - `-Udf300`, shown by `Get-Help`) in the `Fields` parameter set, & `-Data` (or pipeline input) is still accepted in the `Data` parameter set. At least one field must be defined
- `Set-DattoRMMDeviceWarranty -WarrantyDate` is a string in the format `yyyy-MM-dd` instead of a `[datetime]`
- `New-DattoRMMSite` & `Set-DattoRMMSite` send `notes` (`-Notes`, the 1.x `-Note` name still works as an alias) & have the new `-SplashtopAutoInstall` switch, `New-DattoRMMSite` also has `-ProxySettings`
- `New-DattoRMMDeviceJob` has the new `-JobName` & `-JobComponent` parameters, `-Data` still works
- `Set-DattoRMMSiteProxy -Port` is an `[int64]` & `-Username` replaces `-UserName` (PowerShell parameter names are not case sensitive, so nothing changes for callers)
- `Set-DattoRMMAlert` resolves an alert as before & has the new (deprecated by Datto) `-Mute` & `-Unmute` switches
- `Get-DattoRMMDevicePatchPolicy` is new (`/v2/device/{deviceUid}/policies/patch-management`)
- `Get-DattoRMMActivityLog -Page` only accepts `next` or `previous` & `-SearchAfter` accepts multiple values, as defined by the API
- Bug fixes: `Get-DattoRMMJobResult` used an undefined `$DeviceID` variable, `Get-DattoRMMDevice -MacAddress` never set the endpoint, `Invoke-DattoRMMRequest` called `exit 1` (closing the PowerShell session) on errors & never retried read requests, write requests were retried, the token request did not url encode the API keys, & the page details of `-AllResults` were not returned correctly
- `Add-DattoRMMAPIKey -ApiKeySecureString` is now `-ApiSecretKeySecureString` (the 1.x name still works as an alias)
- Functions are documented in the `ActivityLogs` category instead of `Activity-Logs`

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.DattoRMM/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.DattoRMM/tree/main/.github/workflows).

|Script                      |Description                                                                                                  |
|----------------------------|-------------------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1   |Installs the latest ModuleBuilder, Pester, Microsoft.PowerShell.PlatyPS, & PSScriptAnalyzer                  |
|New-PublicFunctions.ps1     |(PowerShell 7+) Regenerates every public function, the manifest entries, & `docs/endpoints.csv` from the spec|
|Get-DattoRMMSpec.ps1        |(PowerShell 7+) Downloads the online spec & saves it as `docs/DattoRMM-<version>.json`                       |
|Compare-DattoRMMSpec.ps1    |Compares the newest local spec in `docs` with the online spec & optionally updates it                         |
|Invoke-ModuleBuild.ps1      |Builds the module & the spec into `build/Celerium.DattoRMM/<version>`                                        |
|Invoke-PesterTests.ps1      |Runs the Pester tests against the source or built module                                                     |
|Invoke-HelpContent.ps1      |Regenerates the GitHub pages documentation in `docs` with Microsoft.PowerShell.PlatyPS                       |
|Publish-CeleriumModule.ps1  |Publishes the built module to the PowerShell Gallery                                                         |

The scripts never delete files. Public functions that are no longer generated are moved to `build/Archive/<date>`.

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-ModuleBuild.ps1 -Version 2.0.0
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built
```

To support a newer version of the API, run `./build/Compare-DattoRMMSpec.ps1` to see what changed in the online spec compared with the newest spec in `docs`. Run `./build/Get-DattoRMMSpec.ps1` to download the online spec as `docs/DattoRMM-<version>.json` (a different file with the same name is first copied to `build/Archive`), then run `./build/New-PublicFunctions.ps1`. The function names of the endpoints are defined in the `$FunctionNameMap` & `$SelectorMap` tables of `New-PublicFunctions.ps1`. The spec is public, no API keys are needed to download it.

**Live tests** make real, read-only GET requests (a small number, because of the rate limits). They are excluded unless the following environment variables are set and the `Live` tag is included:

```posh
$env:DATTORMM_BASE_URI          = 'https://zinfandel-api.centrastage.net'
$env:DATTORMM_API_KEY           = 'your-api-key'
$env:DATTORMM_API_SECRET_KEY    = 'your-api-secret-key'
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.DattoRMM/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.DattoRMM/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.DattoRMM/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.DattoRMM/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.DattoRMM/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.DattoRMM/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.DattoRMM?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.DattoRMM/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.DattoRMM?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.DattoRMM

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.DattoRMM?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.DattoRMM

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.DattoRMM?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.DattoRMM

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.DattoRMM?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.DattoRMM

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.DattoRMM?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.DattoRMM/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.DattoRMM?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.DattoRMM/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.DattoRMM?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.DattoRMM/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.DattoRMM?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.DattoRMM/issues
