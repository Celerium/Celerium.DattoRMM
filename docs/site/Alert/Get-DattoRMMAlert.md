---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Alert
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Alert/Get-DattoRMMAlert.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAlert
---

# Get-DattoRMMAlert

## SYNOPSIS

Fetches data of the alert identified by the given alert Uid

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMAlert [-AlertUid] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMAlert cmdlet invokes the GET method of the /v2/alert/{alertUid} endpoint (Fetches data of the alert identified by the given alert Uid)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/alert/{alertUid} endpoint

## PARAMETERS

### -AlertUid

The UID of the alert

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

Endpoint : GET /v2/alert/{alertUid}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Alert/Get-DattoRMMAlert.html)
