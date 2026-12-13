---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Job
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJob.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMJob
---

# Get-DattoRMMJob

## SYNOPSIS

Fetches data of the job identified by the given job Uid / Fetches components of the job identified by the given job Uid

## SYNTAX

### ByJobUid (Default)

```
Get-DattoRMMJob [-JobUid] <string> [-Raw] [<CommonParameters>]
```

### Component

```
Get-DattoRMMJob [-JobUid] <string> -Component [-Page <long>] [-Max <long>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ ByJobUid ] - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid} endpoint (Fetches data of the job identified by the given job Uid)

Parameter set [ Component ] (-Component) - The Get-DattoRMMJob cmdlet invokes the GET method of the /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/job/{jobUid} endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component
```

Returns the result of the /v2/job/{jobUid}/components endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/job/{jobUid}/components endpoint

### EXAMPLE 4

```powershell
Get-DattoRMMJob -JobUid '00000000-0000-0000-0000-000000000000' -Component -AllResults
```

Returns every item from the /v2/job/{jobUid}/components endpoint by requesting every page of the results

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Component
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Component

Uses the GET /v2/job/{jobUid}/components endpoint (Fetches components of the job identified by the given job Uid)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Component
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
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
Aliases:
- Uid
ParameterSets:
- Name: Component
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: ByJobUid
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
- Name: Component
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
- Name: Component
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

Endpoint : GET /v2/job/{jobUid}
Endpoint : GET /v2/job/{jobUid}/components


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Job/Get-DattoRMMJob.html)
