---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Internal/Import-DattoRMMModuleSettings.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-DattoRMMModuleSettings
---

# Import-DattoRMMModuleSettings

## SYNOPSIS

Imports the DattoRMM BaseURI, API, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-DattoRMMModuleSettings [[-DattoRMMConfigPath] <string>] [[-DattoRMMConfigFile] <string>]
 [-SkipRequestToken] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-DattoRMMModuleSettings cmdlet imports the DattoRMM BaseURI, API, & JSON configuration
information stored in the DattoRMM configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoRMM

The DATTORMM_BASE_URI, DATTORMM_API_KEY, & DATTORMM_API_SECRET_KEY environment variables
are also supported and take precedence over the values stored in the configuration file

## EXAMPLES

### EXAMPLE 1

```powershell
Import-DattoRMMModuleSettings
```

Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the DattoRMM configuration file is:
    $env:USERPROFILE\Celerium.DattoRMM\config.psd1

### EXAMPLE 2

```powershell
Import-DattoRMMModuleSettings -DattoRMMConfigPath C:\Celerium.DattoRMM -DattoRMMConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-DattoRMMModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the DattoRMM configuration file in this example is:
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

### -SkipRequestToken

Kept for compatibility with 1.x, no access token is requested when the settings are imported

The access token is requested by the first API call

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

- [](https://celerium.github.io/Celerium.DattoRMM/site/Internal/Import-DattoRMMModuleSettings.html)
