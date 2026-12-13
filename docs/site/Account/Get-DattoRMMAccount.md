---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Account
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccount.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAccount
---

# Get-DattoRMMAccount

## SYNOPSIS

Fetches the authenticated user's account data

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMAccount [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMAccount cmdlet invokes the GET method of the /v2/account endpoint (Fetches the authenticated user's account data)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAccount
```

Returns the result of the /v2/account endpoint

## PARAMETERS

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

Endpoint : GET /v2/account


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccount.html)
