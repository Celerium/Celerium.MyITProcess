---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Recommendations
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Recommendations/Get-MyITProcessRecommendation.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-MyITProcessRecommendation
---

# Get-MyITProcessRecommendation

## SYNOPSIS

Returns list of all recommendations / Returns list of recommendation's configurations

## SYNTAX

### List (Default)

```
Get-MyITProcessRecommendation [-FilterField <string>] [-FilterPredicate <string>]
 [-FilterCondition <string>] [-FilterOperator <string>] [-QueryFilter <hashtable[]>]
 [-SortField <string>] [-SortDirection <string>] [-SortingRule <hashtable[]>] [-Page <long>]
 [-PageSize <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

### Configuration

```
Get-MyITProcessRecommendation [-RecommendationId] <long> [-FilterField <string>]
 [-FilterPredicate <string>] [-FilterCondition <string>] [-FilterOperator <string>]
 [-QueryFilter <hashtable[]>] [-SortField <string>] [-SortDirection <string>]
 [-SortingRule <hashtable[]>] [-Page <long>] [-PageSize <long>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-MipRecommendation

## DESCRIPTION

Parameter set [ List ] - The Get-MyITProcessRecommendation cmdlet invokes the GET method of the /public-api/v1/recommendations endpoint (Returns list of all recommendations)

Parameter set [ Configuration ] - The Get-MyITProcessRecommendation cmdlet invokes the GET method of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint (Returns list of recommendation's configurations)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-MyITProcessRecommendation
```

Returns the result of the /public-api/v1/recommendations endpoint

### EXAMPLE 2

```powershell
Get-MyITProcessRecommendation -Page 2 -PageSize 10
```

Returns the second page of 10 items from the /public-api/v1/recommendations endpoint

### EXAMPLE 3

```powershell
Get-MyITProcessRecommendation -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'
```

Returns the items of the /public-api/v1/recommendations endpoint whose name contains 'Example'

### EXAMPLE 4

```powershell
Get-MyITProcessRecommendation -SortField 'name' -SortDirection desc
```

Returns the items of the /public-api/v1/recommendations endpoint sorted by name in descending order

### EXAMPLE 5

```powershell
Get-MyITProcessRecommendation -AllResults
```

Returns every item from the /public-api/v1/recommendations endpoint by requesting every page of the results

### EXAMPLE 6

```powershell
Get-MyITProcessRecommendation -RecommendationId 12345
```

Returns the result of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint

### EXAMPLE 7

```powershell
Get-MyITProcessRecommendation -RecommendationId 12345 -Page 2 -PageSize 10
```

Returns the second page of 10 items from the /public-api/v1/recommendations/{recommendationId}/configurations endpoint

### EXAMPLE 8

```powershell
Get-MyITProcessRecommendation -RecommendationId 12345 -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'
```

Returns the items of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint whose name contains 'Example'

### EXAMPLE 9

```powershell
Get-MyITProcessRecommendation -RecommendationId 12345 -SortField 'name' -SortDirection desc
```

Returns the items of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint sorted by name in descending order

### EXAMPLE 10

```powershell
Get-MyITProcessRecommendation -RecommendationId 12345 -AllResults
```

Returns every item from the /public-api/v1/recommendations/{recommendationId}/configurations endpoint by requesting every page of the results

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

When PageSize is not defined 100 items are requested with each page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterCondition

The value to compare the field with

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterField

Filter by a field of the returned items

Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

Used with -FilterPredicate & -FilterCondition

Allowed values:
'id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterOperator

How the filter is combined with the filters defined by -QueryFilter

Default value: and

Allowed values:
'and', 'or'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FilterPredicate

The predicate (operator) used to compare the field with the condition

The available predicates depend on the type of the field

Default value: equal

Allowed values:
'equal', 'notEqual', 'greaterThan', 'lessThan', 'contains'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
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

Defines the page number to return

Default value: 1

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -PageSize

Defines the number of items to return with each page

Default value: 100
Maximum value: 100

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -QueryFilter

One or more query filters, each filter is a hashtable with the field, predicate, condition, & operator keys

Use this parameter to filter by more than one field, such as
@{ field = 'name'; predicate = 'contains'; condition = 'Celerium' }, @{ field = 'isActive'; predicate = 'equal'; condition = 'true'; operator = 'and' }

```yaml
Type: System.Collections.Hashtable[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full API response (page, pageSize, totalCount, & items) instead of only the items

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

### -RecommendationId

Id of the recommendation

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- Id
ParameterSets:
- Name: Configuration
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SortDirection

The direction to sort the field in

Default value: asc

Allowed values:
'asc', 'desc'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SortField

Sort by a field of the returned items

Use 'field.fieldProperty' to sort by a property of a nested object, such as client.name

Allowed values:
'id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SortingRule

One or more sorting rules, each rule is a hashtable with the field & direction keys

Use this parameter to sort by more than one field, such as
@{ field = 'name'; direction = 'asc' }, @{ field = 'createdDate'; direction = 'desc' }

```yaml
Type: System.Collections.Hashtable[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Configuration
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: List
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

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /public-api/v1/recommendations
Endpoint : GET /public-api/v1/recommendations/{recommendationId}/configurations


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Recommendations/Get-MyITProcessRecommendation.html)
