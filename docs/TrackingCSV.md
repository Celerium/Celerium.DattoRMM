---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version.

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below.

[Tracking CSV](https://github.com/Celerium/Celerium.DattoRMM/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-DattoRMMQueryString|N/A|Yes||
|Internal||GET|Get-DattoRMMUriParameter|N/A|Yes||
|Internal||GET|Invoke-DattoRMMRequest|N/A|Yes||
|Internal||PUT|Add-DattoRMMAPIKey|N/A|Yes||
|Internal||GET|Get-DattoRMMAPIKey|N/A|Yes||
|Internal||GET|Get-DattoRMMAccessToken|N/A|Yes||
|Internal||DELETE|Remove-DattoRMMAPIKey|N/A|Yes||
|Internal||POST|Request-DattoRMMAccessToken|N/A|Yes||
|Internal||GET|Test-DattoRMMAPIKey|N/A|Yes||
|Internal||PUT|Add-DattoRMMBaseURI|N/A|Yes||
|Internal||GET|Get-DattoRMMBaseURI|N/A|Yes||
|Internal||DELETE|Remove-DattoRMMBaseURI|N/A|Yes||
|Internal||PUT|Export-DattoRMMModuleSettings|N/A|Yes||
|Internal||GET|Get-DattoRMMModuleSettings|N/A|Yes||
|Internal||GET|Import-DattoRMMModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-DattoRMMModuleSettings|N/A|Yes||
|Account|/v2/account|GET|Get-DattoRMMAccount|Invoke-ExampleDattoRMMAccount|Yes||
|Account|/v2/account/alerts/open|GET|Get-DattoRMMAccountAlert|Invoke-ExampleDattoRMMAccount|Yes|Selector AlertType=Open; Paged|
|Account|/v2/account/alerts/resolved|GET|Get-DattoRMMAccountAlert|Invoke-ExampleDattoRMMAccount|Yes|Selector AlertType=Resolved; Paged|
|Account|/v2/account/components|GET|Get-DattoRMMAccountComponent|Invoke-ExampleDattoRMMAccount|Yes|Paged|
|Account|/v2/account/devices|GET|Get-DattoRMMAccountDevice|Invoke-ExampleDattoRMMAccount|Yes|Paged|
|Account|/v2/account/dnet-site-mappings|GET|Get-DattoRMMAccountDnetSiteMapping||Yes|Paged|
|Account|/v2/account/sites|GET|Get-DattoRMMAccountSite|Invoke-DeviceInventoryExample|Yes|Paged|
|Account|/v2/account/users|GET|Get-DattoRMMAccountUser|Invoke-ExampleDattoRMMAccount|Yes|Paged|
|Account|/v2/account/variable|PUT|New-DattoRMMAccountVariable||Yes|Write|
|Account|/v2/account/variable/{variableId}|POST|Set-DattoRMMAccountVariable||Yes|Write|
|Account|/v2/account/variable/{variableId}|DELETE|Remove-DattoRMMAccountVariable||Yes|Write|
|Account|/v2/account/variables|GET|Get-DattoRMMAccountVariable|Invoke-ExampleDattoRMMAccount|Yes|Paged|
|ActivityLogs|/v2/activity-logs|GET|Get-DattoRMMActivityLog|Invoke-ExampleDattoRMMActivityLog|Yes|Paged|
|Alert|/v2/alert/{alertUid}|GET|Get-DattoRMMAlert||Yes||
|Alert|/v2/alert/{alertUid}/mute|POST|Set-DattoRMMAlert||Yes|Parameter set Mute; Switch Mute; Deprecated; Write|
|Alert|/v2/alert/{alertUid}/resolve|POST|Set-DattoRMMAlert||Yes|Parameter set Resolve; Write|
|Alert|/v2/alert/{alertUid}/unmute|POST|Set-DattoRMMAlert||Yes|Parameter set Unmute; Switch Unmute; Deprecated; Write|
|Audit|/v2/audit/device/macAddress/{macAddress}|GET|Get-DattoRMMAuditDevice||Yes|Parameter set ByMacAddress|
|Audit|/v2/audit/device/{deviceUid}|GET|Get-DattoRMMAuditDevice||Yes|Parameter set ByDeviceUid|
|Audit|/v2/audit/device/{deviceUid}/software|GET|Get-DattoRMMAuditDevice||Yes|Parameter set Software; Switch Software; Paged|
|Audit|/v2/audit/esxihost/{deviceUid}|GET|Get-DattoRMMAuditESXI||Yes||
|Audit|/v2/audit/printer/{deviceUid}|GET|Get-DattoRMMAuditPrint||Yes||
|Device|/v2/device/id/{deviceId}|GET|Get-DattoRMMDevice||Yes|Parameter set ById|
|Device|/v2/device/macAddress/{macAddress}|GET|Get-DattoRMMDevice||Yes|Parameter set ByMacAddress|
|Device|/v2/device/{deviceUid}|GET|Get-DattoRMMDevice||Yes|Parameter set ByDeviceUid|
|Device|/v2/device/{deviceUid}/alerts/open|GET|Get-DattoRMMDeviceAlert||Yes|Selector AlertType=Open; Paged|
|Device|/v2/device/{deviceUid}/alerts/resolved|GET|Get-DattoRMMDeviceAlert||Yes|Selector AlertType=Resolved; Paged|
|Device|/v2/device/{deviceUid}/patch-now|PUT|New-DattoRMMDevicePatchNow||Yes|Write|
|Device|/v2/device/{deviceUid}/patches|GET|Get-DattoRMMDevicePatch||Yes|Paged|
|Device|/v2/device/{deviceUid}/policies/patch-management|GET|Get-DattoRMMDevicePatchPolicy||Yes|Paged|
|Device|/v2/device/{deviceUid}/quickjob|PUT|New-DattoRMMDeviceJob||Yes|Write|
|Device|/v2/device/{deviceUid}/site/{siteUid}|PUT|Move-DattoRMMDevice||Yes|Write|
|Device|/v2/device/{deviceUid}/udf|POST|Set-DattoRMMDeviceUDF||Yes|Write|
|Device|/v2/device/{deviceUid}/warranty|POST|Set-DattoRMMDeviceWarranty||Yes|Write|
|Filter|/v2/filter/custom-filters|GET|Get-DattoRMMFilter||Yes|Selector FilterType=Custom; Paged|
|Filter|/v2/filter/default-filters|GET|Get-DattoRMMFilter||Yes|Selector FilterType=Default; Paged|
|Job|/v2/job/{jobUid}|GET|Get-DattoRMMJob||Yes|Parameter set ByJobUid|
|Job|/v2/job/{jobUid}/components|GET|Get-DattoRMMJob||Yes|Parameter set Component; Switch Component; Paged|
|Job|/v2/job/{jobUid}/results/{deviceUid}|GET|Get-DattoRMMJobResult||Yes|Parameter set Result|
|Job|/v2/job/{jobUid}/results/{deviceUid}/stderr|GET|Get-DattoRMMJobResult||Yes|Parameter set StdErr; Switch StdErr|
|Job|/v2/job/{jobUid}/results/{deviceUid}/stdout|GET|Get-DattoRMMJobResult||Yes|Parameter set StdOut; Switch StdOut|
|Site|/v2/site|PUT|New-DattoRMMSite||Yes|Write|
|Site|/v2/site/{siteUid}|GET|Get-DattoRMMSite|Invoke-DeviceInventoryExample|Yes||
|Site|/v2/site/{siteUid}|POST|Set-DattoRMMSite||Yes|Write|
|Site|/v2/site/{siteUid}/alerts/open|GET|Get-DattoRMMSiteAlert|Invoke-DeviceInventoryExample|Yes|Selector AlertType=Open; Paged|
|Site|/v2/site/{siteUid}/alerts/resolved|GET|Get-DattoRMMSiteAlert|Invoke-DeviceInventoryExample|Yes|Selector AlertType=Resolved; Paged|
|Site|/v2/site/{siteUid}/devices|GET|Get-DattoRMMSiteDevice|Invoke-DeviceInventoryExample|Yes|Parameter set Device; Paged|
|Site|/v2/site/{siteUid}/devices/network-interface|GET|Get-DattoRMMSiteDevice|Invoke-DeviceInventoryExample|Yes|Parameter set NetworkInterface; Switch NetworkInterface; Paged|
|Site|/v2/site/{siteUid}/filters|GET|Get-DattoRMMSiteFilter||Yes|Paged|
|Site|/v2/site/{siteUid}/patches|GET|Get-DattoRMMSitePatch||Yes|Paged|
|Site|/v2/site/{siteUid}/settings|GET|Get-DattoRMMSiteSetting||Yes||
|Site|/v2/site/{siteUid}/settings/proxy|POST|Set-DattoRMMSiteProxy||Yes|Write|
|Site|/v2/site/{siteUid}/settings/proxy|DELETE|Remove-DattoRMMSiteProxy||Yes|Write|
|Site|/v2/site/{siteUid}/variable|PUT|New-DattoRMMSiteVariable||Yes|Write|
|Site|/v2/site/{siteUid}/variable/{variableId}|POST|Set-DattoRMMSiteVariable||Yes|Write|
|Site|/v2/site/{siteUid}/variable/{variableId}|DELETE|Remove-DattoRMMSiteVariable||Yes|Write|
|Site|/v2/site/{siteUid}/variables|GET|Get-DattoRMMSiteVariable||Yes|Paged|
|System|/v2/system/pagination|GET|Get-DattoRMMSystem||Yes|Parameter set Pagination; Switch Pagination|
|System|/v2/system/request_rate|GET|Get-DattoRMMSystem||Yes|Parameter set RequestRate; Switch RequestRate|
|System|/v2/system/status|GET|Get-DattoRMMSystem||Yes|Parameter set Status; Switch Status (default)|
|User|/v2/user/resetApiKeys|POST|Reset-DattoRMMUserApiKey||Yes|Write|
