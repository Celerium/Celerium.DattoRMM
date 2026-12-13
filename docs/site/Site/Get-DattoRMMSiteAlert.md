---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Site
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteAlert.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMSiteAlert
---

# Get-DattoRMMSiteAlert

## SYNOPSIS

Fetches the open alerts of the site identified by the given site Uid / Fetches the resolved alerts of the site identified by the given site Uid

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMSiteAlert [-SiteUid] <string> [-Page <long>] [-Max <long>] [-Muted]
 [-AlertType <string>] [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

-AlertType Open - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/open endpoint (Fetches the open alerts of the site identified by the given site Uid)

If the muted parameter is not provided, both muted and umuted alerts will be queried.

-AlertType Resolved - The Get-DattoRMMSiteAlert cmdlet invokes the GET method of the /v2/site/{siteUid}/alerts/resolved endpoint (Fetches the resolved alerts of the site identified by the given site Uid)

If the muted parameter is not provided, both muted and umuted alerts will be queried.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/site/{siteUid}/alerts/open endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/open endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AllResults
```

Returns every item from the /v2/site/{siteUid}/alerts/open endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved
```

Returns the result of the /v2/site/{siteUid}/alerts/resolved endpoint

### EXAMPLE 5

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/site/{siteUid}/alerts/resolved endpoint

### EXAMPLE 6

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType Resolved -AllResults
```

Returns every item from the /v2/site/{siteUid}/alerts/resolved endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-DattoRMMSiteAlert -SiteUid '00000000-0000-0000-0000-000000000000' -AlertType All
```

Returns the results of every endpoint of the function, one after the other

## PARAMETERS

### -AlertType

Defines which alerts are returned

Open = GET /v2/site/{siteUid}/alerts/open
Resolved = GET /v2/site/{siteUid}/alerts/resolved
All = every endpoint above, the results are returned one after the other

Default value: Open

```yaml
Type: System.String
DefaultValue: Open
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

### -AllResults

Returns all items from the endpoint by requesting every page of the results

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

### -Max

Defines the number of items to return with each page, by default the maximum page size of the account is used

```yaml
Type: System.Int64
DefaultValue: 0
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

### -Muted

Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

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

### -Page

Defines the page number to return, the first page is page 0

```yaml
Type: System.Int64
DefaultValue: 0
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
- Name: (All)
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

Endpoint : GET /v2/site/{siteUid}/alerts/open
Endpoint : GET /v2/site/{siteUid}/alerts/resolved


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteAlert.html)
