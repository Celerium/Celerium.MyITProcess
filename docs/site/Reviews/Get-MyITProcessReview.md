---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Reviews
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Reviews/Get-MyITProcessReview.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-MyITProcessReview
---

# Get-MyITProcessReview

## SYNOPSIS

Returns list of all active reviews / Returns list of categories up for review

## SYNTAX

### List (Default)

```
Get-MyITProcessReview [-FilterField <string>] [-FilterPredicate <string>]
 [-FilterCondition <string>] [-FilterOperator <string>] [-QueryFilter <hashtable[]>]
 [-SortField <string>] [-SortDirection <string>] [-SortingRule <hashtable[]>] [-Page <long>]
 [-PageSize <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

### Overdue

```
Get-MyITProcessReview -OverdueReviews [-FilterField <string>] [-FilterPredicate <string>]
 [-FilterCondition <string>] [-FilterOperator <string>] [-QueryFilter <hashtable[]>]
 [-SortField <string>] [-SortDirection <string>] [-SortingRule <hashtable[]>] [-Page <long>]
 [-PageSize <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-MipReview

## DESCRIPTION

Parameter set [ List ] - The Get-MyITProcessReview cmdlet invokes the GET method of the /public-api/v1/reviews endpoint (Returns list of all active reviews)

Parameter set [ Overdue ] - The Get-MyITProcessReview cmdlet invokes the GET method of the /public-api/v1/reviews/categories/overdue endpoint (Returns list of categories up for review)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-MyITProcessReview
```

Returns the result of the /public-api/v1/reviews endpoint

### EXAMPLE 2

```powershell
Get-MyITProcessReview -Page 2 -PageSize 10
```

Returns the second page of 10 items from the /public-api/v1/reviews endpoint

### EXAMPLE 3

```powershell
Get-MyITProcessReview -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'
```

Returns the items of the /public-api/v1/reviews endpoint whose name contains 'Example'

### EXAMPLE 4

```powershell
Get-MyITProcessReview -SortField 'name' -SortDirection desc
```

Returns the items of the /public-api/v1/reviews endpoint sorted by name in descending order

### EXAMPLE 5

```powershell
Get-MyITProcessReview -AllResults
```

Returns every item from the /public-api/v1/reviews endpoint by requesting every page of the results

### EXAMPLE 6

```powershell
Get-MyITProcessReview -OverdueReviews
```

Returns the result of the /public-api/v1/reviews/categories/overdue endpoint

### EXAMPLE 7

```powershell
Get-MyITProcessReview -OverdueReviews -Page 2 -PageSize 10
```

Returns the second page of 10 items from the /public-api/v1/reviews/categories/overdue endpoint

### EXAMPLE 8

```powershell
Get-MyITProcessReview -OverdueReviews -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'
```

Returns the items of the /public-api/v1/reviews/categories/overdue endpoint whose name contains 'Example'

### EXAMPLE 9

```powershell
Get-MyITProcessReview -OverdueReviews -SortField 'name' -SortDirection desc
```

Returns the items of the /public-api/v1/reviews/categories/overdue endpoint sorted by name in descending order

### EXAMPLE 10

```powershell
Get-MyITProcessReview -OverdueReviews -AllResults
```

Returns every item from the /public-api/v1/reviews/categories/overdue endpoint by requesting every page of the results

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
- Name: Overdue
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
- Name: Overdue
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
'id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Overdue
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
- Name: Overdue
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
- Name: Overdue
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

### -OverdueReviews

Returns the categories that are up for review (overdue) instead of the reviews

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Overdue
  Position: Named
  IsRequired: true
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
- Name: Overdue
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
- Name: Overdue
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
- Name: Overdue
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
- Name: Overdue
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
'id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Overdue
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
- Name: Overdue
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

## OUTPUTS

## NOTES

Endpoint : GET /public-api/v1/reviews
Endpoint : GET /public-api/v1/reviews/categories/overdue


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Reviews/Get-MyITProcessReview.html)
