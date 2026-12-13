---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Site
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Site/New-DattoRMMSiteVariable.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: PUT
PlatyPS schema version: 2024-05-01
title: New-DattoRMMSiteVariable
---

# New-DattoRMMSiteVariable

## SYNOPSIS

Creates a site variable in the site identified by the given site Uid

## SYNTAX

### Parameters (Default)

```
New-DattoRMMSiteVariable [-SiteUid] <string> [-Name <string>] [-Value <string>] [-Masked] [-Raw]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Data

```
New-DattoRMMSiteVariable [-SiteUid] <string> -Data <Object> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-DattoRMMSiteVariable cmdlet invokes the PUT method of the /v2/site/{siteUid}/variable endpoint (Creates a site variable in the site identified by the given site Uid)

This is a write function.
It changes data in Datto RMM.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -WhatIf
```

Shows the PUT request to the /v2/site/{siteUid}/variable endpoint without sending it

### EXAMPLE 2

```powershell
New-DattoRMMSiteVariable -SiteUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf
```

Shows the PUT request with the request body defined in $Body without sending it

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

### -Data

Defines the whole request body.
Accepts a hashtable, an object, or a JSON string

Used instead of the other body parameters

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Data
  Position: Named
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Masked

Variable masking (hiding)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Parameters
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Name

Variable name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Parameters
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
- Name: Data
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Parameters
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Value

Variable value

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Parameters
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

### System.String

{{ Fill in the Description }}

### System.Object

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : PUT /v2/site/{siteUid}/variable


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Site/New-DattoRMMSiteVariable.html)
