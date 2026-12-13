---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Export-DattoRMMModuleSettings.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-DattoRMMModuleSettings
---

# Export-DattoRMMModuleSettings

## SYNOPSIS

Exports the DattoRMM BaseURI, API, & JSON configuration information to file

## SYNTAX

### Set (Default)

```
Export-DattoRMMModuleSettings [[-DattoRMMConfigPath] <string>] [[-DattoRMMConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Export-DattoRMMModuleSettings cmdlet exports the DattoRMM BaseURI, API, & JSON configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTORMM_BASE_URI,
DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables or a secret store instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-DattoRMMModuleSettings
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's DattoRMM configuration file located at:
    $env:USERPROFILE\Celerium.DattoRMM\config.psd1

### EXAMPLE 2

```powershell
Export-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's DattoRMM configuration file located at:
    C:\Celerium.DattoRMM\MyConfig.psd1

## PARAMETERS

### -DattoRMMConfigFile

Define the name of the DattoRMM configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- DattoRMMConfFile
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

### -DattoRMMConfigPath

Define the location to store the DattoRMM configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoRMM

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoRMM"}else{".Celerium.DattoRMM"}) )
SupportsWildcards: false
Aliases:
- DattoRMMConfPath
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

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Export-DattoRMMModuleSettings.html)
