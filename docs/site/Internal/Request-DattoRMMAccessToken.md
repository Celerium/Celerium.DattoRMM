---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Request-DattoRMMAccessToken.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: POST
PlatyPS schema version: 2024-05-01
title: Request-DattoRMMAccessToken
---

# Request-DattoRMMAccessToken

## SYNOPSIS

Requests an OAuth access token from the Datto RMM API

## SYNTAX

### RequestToken (Default)

```
Request-DattoRMMAccessToken [[-BaseUri] <string>] [[-ApiKey] <string>] [[-ApiSecretKey] <string>]
 [-Force] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-DattoRMMAccessToken

## DESCRIPTION

The Request-DattoRMMAccessToken cmdlet exchanges the API key & secret key for an
OAuth bearer token (POST <BaseUri>/auth/oauth/token) that authenticates all API calls

The token is cached in the DattoRMMModuleAccessToken global variable together with the
time it expires.
The cached token is returned until it expires (a new token is requested
5 minutes before it expires), use -Force to always request a new token

This is an internal function that is used by Invoke-DattoRMMRequest, it is not
required to run it before calling other functions

## EXAMPLES

### EXAMPLE 1

```powershell
Request-DattoRMMAccessToken
```

Returns the cached access token or requests a new access token with the keys
defined by Add-DattoRMMAPIKey

### EXAMPLE 2

```powershell
Request-DattoRMMAccessToken -Force
```

Requests a new access token

## PARAMETERS

### -ApiKey

Defines the API key

By default the value defined by Add-DattoRMMAPIKey is used

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiSecretKey

Defines the API secret key

By default the value defined by Add-DattoRMMAPIKey is used

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -BaseUri

Defines the base URI of the Datto RMM API, such as https://zinfandel-api.centrastage.net

By default the value defined by Add-DattoRMMBaseURI is used

```yaml
Type: System.String
DefaultValue: $DattoRMMModuleBaseUri
SupportsWildcards: false
Aliases:
- ApiUri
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

### -Force

Requests a new access token even if the cached token is still valid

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

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Request-DattoRMMAccessToken.html)
