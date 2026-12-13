---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Filter
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Filter/Get-DattoRMMFilter.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMFilter
---

# Get-DattoRMMFilter

## SYNOPSIS

Fetches the default device filters / Fetches the custom device filters for the user (using administrator role)

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMFilter [[-Page] <long>] [[-Max] <long>] [[-FilterType] <string>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

-FilterType Default - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/default-filters endpoint (Fetches the default device filters)

-FilterType Custom - The Get-DattoRMMFilter cmdlet invokes the GET method of the /v2/filter/custom-filters endpoint (Fetches the custom device filters for the user (using administrator role))

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMFilter
```

Returns the result of the /v2/filter/default-filters endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMFilter -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/filter/default-filters endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMFilter -AllResults
```

Returns every item from the /v2/filter/default-filters endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoRMMFilter -FilterType Custom
```

Returns the result of the /v2/filter/custom-filters endpoint

### EXAMPLE 5

```powershell
Get-DattoRMMFilter -FilterType Custom -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/filter/custom-filters endpoint

### EXAMPLE 6

```powershell
Get-DattoRMMFilter -FilterType Custom -AllResults
```

Returns every item from the /v2/filter/custom-filters endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-DattoRMMFilter -FilterType All
```

Returns the results of every endpoint of the function, one after the other

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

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

### -FilterType

Defines which device filters are returned

Default = GET /v2/filter/default-filters
Custom = GET /v2/filter/custom-filters
All = every endpoint above, the results are returned one after the other

Default value: Default

```yaml
Type: System.String
DefaultValue: Default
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

### -Max

Defines the number of items to return with each page, by default the maximum page size of the account is used

```yaml
Type: System.Int64
DefaultValue: 0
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

### -Page

Defines the page number to return, the first page is page 0

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/filter/default-filters
Endpoint : GET /v2/filter/custom-filters


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Filter/Get-DattoRMMFilter.html)
