---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Site
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteSetting.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMSiteSetting
---

# Get-DattoRMMSiteSetting

## SYNOPSIS

Fetches settings of the site identified by the given site Uid

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMSiteSetting [-SiteUid] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMSiteSetting cmdlet invokes the GET method of the /v2/site/{siteUid}/settings endpoint (Fetches settings of the site identified by the given site Uid)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMSiteSetting -SiteUid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v2/site/{siteUid}/settings endpoint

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

Endpoint : GET /v2/site/{siteUid}/settings


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Site/Get-DattoRMMSiteSetting.html)
