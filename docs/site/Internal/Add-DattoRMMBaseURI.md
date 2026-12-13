---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMBaseURI.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-DattoRMMBaseURI
---

# Add-DattoRMMBaseURI

## SYNOPSIS

Sets the base URI for the Datto RMM API connection

## SYNTAX

### PreDefinedUri (Default)

```
Add-DattoRMMBaseURI -DataCenter <string> [-BaseApiUri <string>] [<CommonParameters>]
```

### CustomUri

```
Add-DattoRMMBaseURI [-BaseUri] <string> [-BaseApiUri <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-DattoRMMBaseURI

## DESCRIPTION

The Add-DattoRMMBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

Datto RMM accounts are hosted on different platforms (Pinotage, Merlot, Concord, Vidal,
Zinfandel, & Syrah) & each platform has its own API URI.
The API URI of an account is shown
in the Datto RMM web portal under Setup > Global Settings > Access Control

Only the scheme and host of the URL are kept.
The URL of the Datto RMM web portal
(https://<platform>.rmm.datto.com) is converted to the API URI of the platform
(https://<platform>-api.centrastage.net)

Any cached access token is removed because a token is only valid for its platform

## EXAMPLES

### EXAMPLE 1

```powershell
Add-DattoRMMBaseURI -DataCenter Zinfandel
```

The base URI will use https://zinfandel-api.centrastage.net

### EXAMPLE 2

```powershell
Add-DattoRMMBaseURI -BaseUri 'https://zinfandel.rmm.datto.com'
```

The web portal URL is converted & the base URI will use https://zinfandel-api.centrastage.net

### EXAMPLE 3

```powershell
'https://myapi.gateway.celerium.org' | Add-DattoRMMBaseURI
```

The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

## PARAMETERS

### -BaseApiUri

Sets the API path that is added to the base URI

The API version (/v2) is part of the path of each function, a trailing version
such as /api/v2 (the 1.x default) is removed

Default value: /api

```yaml
Type: System.String
DefaultValue: /api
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

### -BaseUri

Sets the base URI for the Datto RMM API connection

The URL must use https

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: CustomUri
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DataCenter

Defines the platform (data center) of the Datto RMM account, which sets a predefined base URI

Allowed values:
'Pinotage', 'Merlot', 'Concord', 'Vidal', 'Zinfandel', 'Syrah'

Pinotage    = https://pinotage-api.centrastage.net
Merlot      = https://merlot-api.centrastage.net
Concord     = https://concord-api.centrastage.net
Vidal       = https://vidal-api.centrastage.net
Zinfandel   = https://zinfandel-api.centrastage.net
Syrah       = https://syrah-api.centrastage.net

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- Platform
ParameterSets:
- Name: PreDefinedUri
  Position: Named
  IsRequired: true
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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMBaseURI.html)
