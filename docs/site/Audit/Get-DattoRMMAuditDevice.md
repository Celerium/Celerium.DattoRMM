---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Audit
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditDevice.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAuditDevice
---

# Get-DattoRMMAuditDevice

## SYNOPSIS

Fetches audit data of the generic device identified the given device Uid / Fetches audited software of the generic device identified the given device Uid / Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX

## SYNTAX

### ByDeviceUid (Default)

```
Get-DattoRMMAuditDevice [-DeviceUid] <string> [-Raw] [<CommonParameters>]
```

### Software

```
Get-DattoRMMAuditDevice [-DeviceUid] <string> -Software [-Page <long>] [-Max <long>] [-AllResults]
 [-Raw] [<CommonParameters>]
```

### ByMacAddress

```
Get-DattoRMMAuditDevice [-MacAddress] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ByDeviceUid ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid} endpoint (Fetches audit data of the generic device identified the given device Uid)

The device class must be of type "device".

Parameter set [ Software ] (-Software) - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

The device class must be of type "device".

Parameter set [ ByMacAddress ] - The Get-DattoRMMAuditDevice cmdlet invokes the GET method of the /v2/audit/device/macAddress/{macAddress} endpoint (Fetches audit data of the generic device(s) identified the given MAC address in format: XXXXXXXXXXXX)

The device class must be of type "device".

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/audit/device/{deviceUid} endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software
```

Returns the result of the /v2/audit/device/{deviceUid}/software endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/audit/device/{deviceUid}/software endpoint

### EXAMPLE 4

```powershell
Get-DattoRMMAuditDevice -DeviceUid '00000000-0000-0000-0000-000000000000' -Software -AllResults
```

Returns every item from the /v2/audit/device/{deviceUid}/software endpoint by requesting every page of the results

### EXAMPLE 5

```powershell
Get-DattoRMMAuditDevice -MacAddress '001122334455'
```

Returns the result of the /v2/audit/device/macAddress/{macAddress} endpoint

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Software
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
- Name: Software
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: ByDeviceUid
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -MacAddress

The MAC address of the device in the format XXXXXXXXXXXX

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByMacAddress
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
- Name: Software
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
- Name: Software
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

### -Software

Uses the GET /v2/audit/device/{deviceUid}/software endpoint (Fetches audited software of the generic device identified the given device Uid)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Software
  Position: Named
  IsRequired: true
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

Endpoint : GET /v2/audit/device/{deviceUid}
Endpoint : GET /v2/audit/device/{deviceUid}/software
Endpoint : GET /v2/audit/device/macAddress/{macAddress}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Audit/Get-DattoRMMAuditDevice.html)
