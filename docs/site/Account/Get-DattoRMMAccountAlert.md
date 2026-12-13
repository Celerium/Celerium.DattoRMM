---
document type: cmdlet
external help file: Celerium.DattoRMM-Help.xml
grand_parent: Account
HelpUri: https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountAlert.html
Locale: en-US
Module Name: Celerium.DattoRMM
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoRMMAccountAlert
---

# Get-DattoRMMAccountAlert

## SYNOPSIS

Fetches open alerts of the authenticated user's account / Fetches resolved alerts of the authenticated user's account

## SYNTAX

### __AllParameterSets

```
Get-DattoRMMAccountAlert [[-Page] <long>] [[-Max] <long>] [[-AlertType] <string>] [-Muted]
 [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

-AlertType Open - The Get-DattoRMMAccountAlert cmdlet invokes the GET method of the /v2/account/alerts/open endpoint (Fetches open alerts of the authenticated user's account)

If the muted parameter is not provided, both muted and umuted alerts will be queried.

-AlertType Resolved - The Get-DattoRMMAccountAlert cmdlet invokes the GET method of the /v2/account/alerts/resolved endpoint (Fetches resolved alerts of the authenticated user's account)

If the muted parameter is not provided, both muted and umuted alerts will be queried.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoRMMAccountAlert
```

Returns the result of the /v2/account/alerts/open endpoint

### EXAMPLE 2

```powershell
Get-DattoRMMAccountAlert -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/account/alerts/open endpoint

### EXAMPLE 3

```powershell
Get-DattoRMMAccountAlert -AllResults
```

Returns every item from the /v2/account/alerts/open endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoRMMAccountAlert -AlertType Resolved
```

Returns the result of the /v2/account/alerts/resolved endpoint

### EXAMPLE 5

```powershell
Get-DattoRMMAccountAlert -AlertType Resolved -Page 1 -Max 10
```

Returns the second page (pages start at 0) of 10 items from the /v2/account/alerts/resolved endpoint

### EXAMPLE 6

```powershell
Get-DattoRMMAccountAlert -AlertType Resolved -AllResults
```

Returns every item from the /v2/account/alerts/resolved endpoint by requesting every page of the results

### EXAMPLE 7

```powershell
Get-DattoRMMAccountAlert -AlertType All
```

Returns the results of every endpoint of the function, one after the other

## PARAMETERS

### -AlertType

Defines which alerts are returned

Open = GET /v2/account/alerts/open
Resolved = GET /v2/account/alerts/resolved
All = every endpoint above, the results are returned one after the other

Default value: Open

```yaml
Type: System.String
DefaultValue: Open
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

### -Muted

Returns only the muted alerts (Datto RMM no longer supports muting alerts since the 8.9.0 release)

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

Endpoint : GET /v2/account/alerts/open
Endpoint : GET /v2/account/alerts/resolved


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoRMM/site/Account/Get-DattoRMMAccountAlert.html)
