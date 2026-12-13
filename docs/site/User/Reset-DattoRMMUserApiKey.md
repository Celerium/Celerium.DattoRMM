---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: User
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/User/Reset-DattoRMMUserApiKey.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: POST
PlatyPS schema version: 2024-05-01
title: Reset-DattoRMMUserApiKey
---

# Reset-DattoRMMUserApiKey

## SYNOPSIS

Resets the authenticated user's API access and secret keys

## SYNTAX

### __AllParameterSets

```
Reset-DattoRMMUserApiKey [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Reset-DattoRMMUserApiKey cmdlet invokes the POST method of the /v2/user/resetApiKeys endpoint (Resets the authenticated user's API access and secret keys)

The current API keys stop working immediately.
The new keys are returned & must be added with Add-DattoRMMAPIKey before any other request can be made

This is a write function.
It changes data in Datto RMM.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Reset-DattoRMMUserApiKey -WhatIf
```

Shows the POST request to the /v2/user/resetApiKeys endpoint without sending it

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

## OUTPUTS

## NOTES

Endpoint : POST /v2/user/resetApiKeys


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/User/Reset-DattoRMMUserApiKey.html)
