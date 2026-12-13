---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Device
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevice.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMDevice
---

# Get-DattoRMMDevice

## SYNOPSIS

Fetches data of the device identified by the given device Uid / Fetches data of the device identified by the given device Id / Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX

## SYNTAX

### ByDeviceUid (Default)

```
Get-DattoRMMDevice [-DeviceUid] <string> [-Raw] [<CommonParameters>]
```

### ById

```
Get-DattoRMMDevice [-DeviceId] <long> [-Raw] [<CommonParameters>]
```

### ByMacAddress

```
Get-DattoRMMDevice [-MacAddress] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ByDeviceUid ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/{deviceUid} endpoint (Fetches data of the device identified by the given device Uid)

Parameter set [ ById ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/id/{deviceId} endpoint (Fetches data of the device identified by the given device Id)

Parameter set [ ByMacAddress ] - The Get-DattoRMMDevice cmdlet invokes the GET method of the /v2/device/macAddress/{macAddress} endpoint (Fetches data of the device(s) identified by the given MAC address in format: XXXXXXXXXXXX)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMDevice -DeviceUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/device/{deviceUid} endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMDevice -DeviceId 12345
```

Returns the result of the /v2/device/id/{deviceId} endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMDevice -MacAddress '001122334455'
```

Returns the result of the /v2/device/macAddress/{macAddress} endpoint

## PARAMETERS

### -DeviceId

The ID of the device

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- Id
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v2/device/{deviceUid}
Endpoint : GET /v2/device/id/{deviceId}
Endpoint : GET /v2/device/macAddress/{macAddress}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Device/Get-DattoRMMDevice.html)
