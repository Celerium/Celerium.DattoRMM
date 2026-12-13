---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: System
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/System/Get-DattoRMMSystem.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMSystem
---

# Get-DattoRMMSystem

## SYNOPSIS

Fetches the system status (start date, status and version) / Fetches the pagination configurations / Fetches the request rate status for the authenticated user's account

## SYNTAX

### Status (Default)

```
Get-DattoRMMSystem [-Status] [-Raw] [<CommonParameters>]
```

### Pagination

```
Get-DattoRMMSystem -Pagination [-Raw] [<CommonParameters>]
```

### RequestRate

```
Get-DattoRMMSystem -RequestRate [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Status ] (-Status) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/status endpoint (Fetches the system status (start date, status and version))

An API access token is not necessary.

Parameter set [ Pagination ] (-Pagination) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/pagination endpoint (Fetches the pagination configurations)

Parameter set [ RequestRate ] (-RequestRate) - The Get-DattoRMMSystem cmdlet invokes the GET method of the /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMSystem
```

Returns the result of the /v2/system/status endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMSystem -Pagination
```

Returns the result of the /v2/system/pagination endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMSystem -RequestRate
```

Returns the result of the /v2/system/request_rate endpoint

## PARAMETERS

### -Pagination

Uses the GET /v2/system/pagination endpoint (Fetches the pagination configurations)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Pagination
  Position: Named
  IsRequired: true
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

### -RequestRate

Uses the GET /v2/system/request_rate endpoint (Fetches the request rate status for the authenticated user's account)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: RequestRate
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Status

Uses the GET /v2/system/status endpoint (Fetches the system status (start date, status and version))

This is the default, the switch is optional

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Status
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

## OUTPUTS

## NOTES

Endpoint : GET /v2/system/status
Endpoint : GET /v2/system/pagination
Endpoint : GET /v2/system/request_rate


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/System/Get-DattoRMMSystem.html)
