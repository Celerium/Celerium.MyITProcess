---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessUriParameter.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-MyITProcessUriParameter
---

# Get-MyITProcessUriParameter

## SYNOPSIS

Gets the query string parameters from a public function

## SYNTAX

### __AllParameterSets

```
Get-MyITProcessUriParameter [-BoundParameter] <hashtable> [[-Exclude] <string[]>]
 [[-NameMap] <hashtable>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-MyITProcessUriParameter cmdlet filters the bound parameters of a public
function down to only the ones that are sent as query string parameters

PowerShell common parameters, module parameters (AllResults, Raw, & OutFile), and any
parameter used elsewhere in the request (path, header, & body parameters) are removed

The filter & sort parameters are converted to the query objects that the MyITProcess API expects
    FilterField, FilterPredicate, FilterCondition, FilterOperator, & QueryFilter = queryFilters
    SortField, SortDirection, & SortingRule                                   = sortingRules

A sorting rule without a direction is sent with the asc direction because MyITProcess requires it

This is an internal helper function that is used by all public functions

## EXAMPLES

### EXAMPLE 1

```powershell
Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters -Exclude 'RecommendationId'
```

Returns a hashtable of all bound parameters except common parameters & RecommendationId

### EXAMPLE 2

```powershell
Get-MyITProcessUriParameter -BoundParameter @{ FilterField = 'name'; FilterPredicate = 'contains'; FilterCondition = 'Celerium' }
```

Returns @{ queryFilters = @( [ordered]@{ field = 'name'; predicate = 'contains'; condition = 'Celerium' } ) }

## PARAMETERS

### -BoundParameter

The $PSBoundParameters hashtable of the calling function

```yaml
Type: System.Collections.Hashtable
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

### -Exclude

Names of parameters that are not query string parameters

```yaml
Type: System.String[]
DefaultValue: '@()'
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

### -NameMap

Hashtable that maps a PowerShell parameter name to the API parameter name

Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (PageSize = pageSize)

```yaml
Type: System.Collections.Hashtable
DefaultValue: '@{}'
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Collections.Hashtable

{{ Fill in the Description }}

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessUriParameter.html)
