---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Site
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteDevice.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMSiteDevice
---

# Get-DattoRMMSiteDevice

## SYNOPSIS

Fetches the devices records of the site identified by the given site Uid / Fetches the shortened devices records with network interface information of the site identified by the given site Uid

## SYNTAX

### Device (Default)

```
Get-DattoRMMSiteDevice [-SiteUid] <string> [-Page <long>] [-Max <long>] [-FilterId <long>]
 [-AllResults] [-Raw] [<CommonParameters>]
```

### NetworkInterface

```
Get-DattoRMMSiteDevice [-SiteUid] <string> -NetworkInterface [-Page <long>] [-Max <long>]
 [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Device ] - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices endpoint (Fetches the devices records of the site identified by the given site Uid)

Parameter set [ NetworkInterface ] (-NetworkInterface) - The Get-DattoRMMSiteDevice cmdlet invokes the GET method of the /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/site/{siteUid}/devices endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults
```

Returns every item from the /v2/site/{siteUid}/devices endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface
```

Returns the result of the /v2/site/{siteUid}/devices/network-interface endpoint

### EXAMPLE 5

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/devices/network-interface endpoint

### EXAMPLE 6

```powershell
Get-DattoRMMSiteDevice -SiteUid '00000000-0000-0000-0000-000000000000' -NetworkInterface -AllResults
```

Returns every item from the /v2/site/{siteUid}/devices/network-interface endpoint by requesting every page of the results

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: NetworkInterface
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Device
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterId

Returns only the devices that match the defined device filter

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Device
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Max

Defines the number of items to return with each page, by default the maximum page size of the account is used

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: NetworkInterface
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Device
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NetworkInterface

Uses the GET /v2/site/{siteUid}/devices/network-interface endpoint (Fetches the shortened devices records with network interface information of the site identified by the given site Uid)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: NetworkInterface
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Page

Defines the page number to return, the first page is page 0

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: NetworkInterface
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Device
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full API response (pageDetails & data) instead of only the data

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SiteUid

The UID of the site

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- Uid
ParameterSets:
- Name: NetworkInterface
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Device
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v2/site/{siteUid}/devices
Endpoint : GET /v2/site/{siteUid}/devices/network-interface


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteDevice.html)
