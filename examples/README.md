<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoRMM/refs/heads/main/.github/images/PoSHGallery_Celerium.DattoRMM.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.DattoRMM_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoRMM/)
- :book: Datto's REST API documentation can be found in the [Datto RMM API guide](https://rmm.datto.com/help/en/Content/2SETUP/APIv2.htm)

Every example in this folder only uses read-only (GET) requests and needs version 2.0.0 or later of the module.

|Script                                                                          |Description                                                                          |
|--------------------------------------------------------------------------------|-------------------------------------------------------------------------------------|
|[Invoke-ExampleDattoRMMAccount.ps1](Invoke-ExampleDattoRMMAccount.ps1)          |Returns a summary of the account (sites, devices, users, components, variables, alerts)|
|[Invoke-ExampleDattoRMMActivityLog.ps1](Invoke-ExampleDattoRMMActivityLog.ps1)  |Returns the device or user activity logs of the last days                            |
|[Invoke-DeviceInventoryExample.ps1](Invoke-DeviceInventoryExample.ps1)          |Returns an inventory of the devices of every site (or one site)                      |

```posh
# The base uri & API keys can also come from Export-DattoRMMModuleSettings or the DATTORMM_* environment variables
.\Invoke-ExampleDattoRMMAccount.ps1 -BaseUri 'https://zinfandel-api.centrastage.net' -ApiKey '12345' -ApiSecretKey (Read-Host -AsSecureString) -Verbose

.\Invoke-DeviceInventoryExample.ps1 -SiteUid '00000000-0000-0000-0000-000000000000' -Path .\DeviceInventory.csv
```

### Legacy examples

:warning: The [Legacy](Legacy) folder keeps the 1.x examples for reference. **They write to Datto RMM** (for example
`Legacy\Invoke-ExampleDattoRMMAccount.ps1` creates, updates, & deletes account variables) and they use the 1.x return
format (`.data`). Only run them against a test account.

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.DattoRMM](https://github.com/Celerium/Celerium.DattoRMM) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>
