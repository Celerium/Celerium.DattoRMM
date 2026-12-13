---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Job
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJobResult.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMJobResult
---

# Get-DattoRMMJobResult

## SYNOPSIS

Fetches job results of the job identified by the job Uid for device identified by the device Uid / Fetches data of the job's StdErr identified by the given job Uid and device Uid / Fetches data of the job's StdOut identified by the given job Uid and device Uid

## SYNTAX

### Result (Default)

```
Get-DattoRMMJobResult [-JobUid] <string> [-DeviceUid] <string> [-Raw] [<CommonParameters>]
```

### StdOut

```
Get-DattoRMMJobResult [-JobUid] <string> [-DeviceUid] <string> -StdOut [-Raw] [<CommonParameters>]
```

### StdErr

```
Get-DattoRMMJobResult [-JobUid] <string> [-DeviceUid] <string> -StdErr [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Result ] - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid} endpoint (Fetches job results of the job identified by the job Uid for device identified by the device Uid)

Parameter set [ StdErr ] (-StdErr) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

Parameter set [ StdOut ] (-StdOut) - The Get-DattoRMMJobResult cmdlet invokes the GET method of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/job/{jobUid}/results/{deviceUid} endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdErr
```

Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMJobResult -JobUid '00000000-0000-0000-0000-000000000000' -DeviceUid '00000000-0000-0000-0000-000000000000' -StdOut
```

Returns the result of the /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint

## PARAMETERS

### -DeviceUid

The UID of the device

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: StdOut
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: StdErr
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Result
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -JobUid

The UID of the job

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: StdOut
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: StdErr
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Result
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

### -StdErr

Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stderr endpoint (Fetches data of the job's StdErr identified by the given job Uid and device Uid)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: StdErr
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -StdOut

Uses the GET /v2/job/{jobUid}/results/{deviceUid}/stdout endpoint (Fetches data of the job's StdOut identified by the given job Uid and device Uid)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: StdOut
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

Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}
Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stderr
Endpoint : GET /v2/job/{jobUid}/results/{deviceUid}/stdout


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJobResult.html)
