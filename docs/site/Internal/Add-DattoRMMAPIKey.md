---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMAPIKey.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-DattoRMMAPIKey
---

# Add-DattoRMMAPIKey

## SYNOPSIS

Sets the API key & secret key used to authenticate all API calls

## SYNTAX

### AsPlainText (Default)

```
Add-DattoRMMAPIKey [-ApiKey] <string> [[-ApiSecretKey] <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-DattoRMMAPIKey [-ApiKey] <string> -ApiSecretKeySecureString <securestring> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-DattoRMMAPIKey

## DESCRIPTION

The Add-DattoRMMAPIKey cmdlet sets the API key & secret key which are used to request the
OAuth access token that authenticates all API calls made to the Datto RMM API

The API key is stored in memory as plain text & the secret key is stored in memory
as a SecureString

Datto RMM API keys are created for an API user in the Datto RMM web portal
    Setup > Users > (user) > API Keys

Any cached access token is removed so that the next API call requests a new access
token with the new keys

## EXAMPLES

### EXAMPLE 1

```powershell
Add-DattoRMMAPIKey -ApiKey '12345'
```

Uses '12345' as the API key & prompts to enter in the secret key which
will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-DattoRMMAPIKey -ApiKey '12345' -ApiSecretKey '123456789'
```

Converts the secret key to a SecureString and stores both keys in global variables

### EXAMPLE 3

```powershell
'123456789' | Add-DattoRMMAPIKey -ApiKey '12345'
```

The secret key is passed in from the pipeline

### EXAMPLE 4

```powershell
Add-DattoRMMAPIKey -ApiKey '12345' -ApiSecretKeySecureString (Read-Host -AsSecureString)
```

Stores an existing SecureString object as the secret key

## PARAMETERS

### -ApiKey

Defines your API key

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiSecretKey

Defines your API secret key as plain text

If neither ApiSecretKey nor ApiSecretKeySecureString is defined the cmdlet will prompt
you to enter the secret key which will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: 1
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiSecretKeySecureString

Input a SecureString object containing the API secret key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases:
- ApiKeySecureString
ParameterSets:
- Name: AsSecureString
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

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Add-DattoRMMAPIKey.html)
