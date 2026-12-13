---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Account
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountComponent.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAccountComponent
---

# Get-DattoRMMAccountComponent

## SYNOPSIS

Fetches the components records of the authenticated user's account

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMAccountComponent [[-Page] <long>] [[-Max] <long>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMAccountComponent cmdlet invokes the GET method of the /v2/account/components endpoint (Fetches the components records of the authenticated user's account)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAccountComponent
```

Returns the result of the /v2/account/components endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMAccountComponent -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/account/components endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMAccountComponent -AllResults
```

Returns every item from the /v2/account/components endpoint by requesting every page of the results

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

### -Max

Defines the number of items to return with each page, by default the maximum page size of the account is used

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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
  Position: 0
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

## OUTPUTS

## NOTES

Endpoint : GET /v2/account/components


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountComponent.html)
