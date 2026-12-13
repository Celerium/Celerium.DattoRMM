---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Device
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevicePatchPolicy.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMDevicePatchPolicy
---

# Get-DattoRMMDevicePatchPolicy

## SYNOPSIS

Fetches the patch-management policies of the device identified by the given device Uid

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMDevicePatchPolicy [-DeviceUid] <string> [-Page <long>] [-Max <long>] [-AllResults]
 [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMDevicePatchPolicy cmdlet invokes the GET method of the /v2/device/{deviceUid}/policies/patch-management endpoint (Fetches the patch-management policies of the device identified by the given device Uid)

Returns a paginated list of patch policies associated with the device, with each policy grouped into scope, schedule, power, approval and rebootBehavior sections.
If the device's site overrides an account policy, the site override is returned.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/device/{deviceUid}/policies/patch-management endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000' -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/device/{deviceUid}/policies/patch-management endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMDevicePatchPolicy -DeviceUid '00000000-0000-0000-0000-000000000000' -AllResults
```

Returns every item from the /v2/device/{deviceUid}/policies/patch-management endpoint by requesting every page of the results

## PARAMETERS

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

### -DeviceUid

The UID of the device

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

Endpoint : GET /v2/device/{deviceUid}/policies/patch-management


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevicePatchPolicy.html)
