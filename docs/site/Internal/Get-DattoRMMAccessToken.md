---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAccessToken.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAccessToken
---

# Get-DattoRMMAccessToken

## SYNOPSIS

Gets the cached Datto RMM access token

## SYNTAX

### Index (Default)

```
Get-DattoRMMAccessToken [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoRMMAccessToken cmdlet gets the cached OAuth access token from the
DattoRMMModuleAccessToken global variable

The token is requested automatically by the first API call, use Request-DattoRMMAccessToken
to request a token manually

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAccessToken
```

Returns the cached access token & the time (UTC) it expires

## PARAMETERS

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

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Get-DattoRMMAccessToken.html)
