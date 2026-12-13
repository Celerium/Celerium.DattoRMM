---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMBaseURI.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMBaseURI
---

# Get-DattoRMMBaseURI

## SYNOPSIS

Shows the Datto RMM base URI

## SYNTAX

### Index (Default)

```
Get-DattoRMMBaseURI [-AndApiUri] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMBaseURI cmdlet shows the Datto RMM base URI from
the global variable

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMBaseURI
```

Shows the Datto RMM base URI value defined in the global variable

### EXAMPLE 2

```powershell
Get-DattoRMMBaseURI -AndApiUri
```

Shows the Datto RMM base URI value with the API path defined in the global variable

## PARAMETERS

### -AndApiUri

Also include the API path (/api)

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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMBaseURI.html)
