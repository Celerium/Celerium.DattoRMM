---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Account
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Account/Remove-DattoRMMAccountVariable.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-DattoRMMAccountVariable
---

# Remove-DattoRMMAccountVariable

## SYNOPSIS

Deletes the account variable identified by the given variable Id

## SYNTAX

### __AllParameterSets

```
Remove-DattoRMMAccountVariable [-VariableId] <long> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-DattoRMMAccountVariable cmdlet invokes the DELETE method of the /v2/account/variable/{variableId} endpoint (Deletes the account variable identified by the given variable Id)

This is a write function.
It changes data in Datto RMM.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-DattoRMMAccountVariable -VariableId 12345 -WhatIf
```

Shows the DELETE request to the /v2/account/variable/{variableId} endpoint without sending it

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -VariableId

The ID of the variable

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- Id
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : DELETE /v2/account/variable/{variableId}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Account/Remove-DattoRMMAccountVariable.html)
