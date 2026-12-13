---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Test-DattoRMMAPIKey.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-DattoRMMAPIKey
---

# Test-DattoRMMAPIKey

## SYNOPSIS

Test the Datto RMM API keys

## SYNTAX

### Test (Default)

```
Test-DattoRMMAPIKey [[-BaseUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Test-DattoRMMAPIKey cmdlet tests the base URI & API keys that
are defined by the Add-DattoRMMBaseURI & Add-DattoRMMAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test requests a new access token & makes a single GET request to
the /v2/account endpoint

A 200 status code means the base URI & API keys are valid.
A 401 status code means
the API keys were not accepted

## EXAMPLES

### EXAMPLE 1

```powershell
Test-DattoRMMAPIKey
```

Tests the base URI & API keys that are defined by the
Add-DattoRMMBaseURI & Add-DattoRMMAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-DattoRMMAPIKey -BaseUri https://zinfandel-api.centrastage.net
```

Tests the defined base URI & the API keys that were defined by
the Add-DattoRMMAPIKey cmdlet

The full test uri in this example is:
    https://zinfandel-api.centrastage.net/api/v2/account

## PARAMETERS

### -BaseUri

Define the base URI for the Datto RMM API connection
using Datto's URI or a custom URI

By default the value used is the one defined by the
Add-DattoRMMBaseURI function

```yaml
Type: System.String
DefaultValue: $DattoRMMModuleBaseUri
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Test-DattoRMMAPIKey.html)
