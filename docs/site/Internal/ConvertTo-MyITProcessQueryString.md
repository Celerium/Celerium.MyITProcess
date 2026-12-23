---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/ConvertTo-MyITProcessQueryString.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-MyITProcessQueryString
---

# ConvertTo-MyITProcessQueryString

## SYNOPSIS

Converts uri filter parameters into a query string

## SYNTAX

### __AllParameterSets

```
ConvertTo-MyITProcessQueryString [[-UriFilter] <hashtable>] [[-MultiValueParameter] <string[]>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The ConvertTo-MyITProcessQueryString cmdlet converts & formats a hashtable
of parameters into a url encoded query string that is later appended to
the resource uri of an API call

This is an internal helper function that is used by Invoke-MyITProcessRequest

Conversion rules:
    - $null values are skipped
    - Arrays are sent as comma separated lists
    - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
    - Booleans are sent as lowercase true\false
    - Hashtables & objects are sent as compressed JSON
    - Arrays of hashtables or objects are sent as repeated key\value pairs with
      one compressed JSON object each (used by queryFilters & sortingRules)

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-MyITProcessQueryString -UriFilter @{ page = 1; pageSize = 10 }
```

Returns 'page=1&pageSize=10'

### EXAMPLE 2

```powershell
ConvertTo-MyITProcessQueryString -UriFilter @{ sortingRules = @( [ordered]@{ field = 'name'; direction = 'desc' } ) }
```

Returns 'sortingRules=%7B%22field%22%3A%22name%22%2C%22direction%22%3A%22desc%22%7D'

### EXAMPLE 3

```powershell
ConvertTo-MyITProcessQueryString -UriFilter @{ states = 'active','expired' } -MultiValueParameter 'states'
```

Returns 'states=active&states=expired'

## PARAMETERS

### -MultiValueParameter

Defines the names of the UriFilter keys that must be sent as repeated
key\value pairs instead of a comma separated list

```yaml
Type: System.String[]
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

### -UriFilter

Hashtable of query string parameters

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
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

### System.Collections.Hashtable

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/ConvertTo-MyITProcessQueryString.html)
