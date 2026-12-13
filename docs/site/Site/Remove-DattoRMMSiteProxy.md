---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Site
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Site/Remove-DattoRMMSiteProxy.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-DattoRMMSiteProxy
---

# Remove-DattoRMMSiteProxy

## SYNOPSIS

Deletes site proxy settings for the site identified by the given site Uid

## SYNTAX

### __AllParameterSets

```
Remove-DattoRMMSiteProxy [-SiteUid] <string> [-Raw] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-DattoRMMSiteProxy cmdlet invokes the DELETE method of the /v2/site/{siteUid}/settings/proxy endpoint (Deletes site proxy settings for the site identified by the given site Uid)

This is a write function.
It changes data in Datto RMM.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-DattoRMMSiteProxy -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf
```

Shows the DELETE request to the /v2/site/{siteUid}/settings/proxy endpoint without sending it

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

### -SiteUid

The UID of the site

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

Endpoint : DELETE /v2/site/{siteUid}/settings/proxy


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Site/Remove-DattoRMMSiteProxy.html)
