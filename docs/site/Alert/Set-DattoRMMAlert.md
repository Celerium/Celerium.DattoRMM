---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Alert
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Alert/Set-DattoRMMAlert.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: POST
PlatyPS schema version: 2024-05-01
title: Set-DattoRMMAlert
---

# Set-DattoRMMAlert

## SYNOPSIS

Resolves the alert identified by the given alert Uid / Alerts can no longer be muted, as of the 8.9.0 release / Alerts can no longer be un-muted, as of the 8.9.0 release

## SYNTAX

### Resolve (Default)

```
Set-DattoRMMAlert [-AlertUid] <string> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Unmute

```
Set-DattoRMMAlert [-AlertUid] <string> -Unmute [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Mute

```
Set-DattoRMMAlert [-AlertUid] <string> -Mute [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ Resolve ] - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/resolve endpoint (Resolves the alert identified by the given alert Uid)

Parameter set [ Mute ] (-Mute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

This endpoint is deprecated by Datto and may be removed in a future API version

Parameter set [ Unmute ] (-Unmute) - The Set-DattoRMMAlert cmdlet invokes the POST method of the /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

This endpoint is deprecated by Datto and may be removed in a future API version

This is a write function.
It changes data in Datto RMM.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -WhatIf
```

Shows the POST request to the /v2/alert/{alertUid}/resolve endpoint without sending it

### EXAMPLE 2

```powershell
Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Mute -WhatIf
```

Shows the POST request to the /v2/alert/{alertUid}/mute endpoint without sending it

### EXAMPLE 3

```powershell
Set-DattoRMMAlert -AlertUid '00000000-0000-0000-0000-000000000000' -Unmute -WhatIf
```

Shows the POST request to the /v2/alert/{alertUid}/unmute endpoint without sending it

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
- Name: Unmute
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Mute
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Resolve
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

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

### -Mute

Uses the POST /v2/alert/{alertUid}/mute endpoint (Alerts can no longer be muted, as of the 8.9.0 release)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Mute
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

### -Unmute

Uses the POST /v2/alert/{alertUid}/unmute endpoint (Alerts can no longer be un-muted, as of the 8.9.0 release)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Unmute
  Position: Named
  IsRequired: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : POST /v2/alert/{alertUid}/resolve
Endpoint : POST /v2/alert/{alertUid}/mute
Endpoint : POST /v2/alert/{alertUid}/unmute


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Alert/Set-DattoRMMAlert.html)
