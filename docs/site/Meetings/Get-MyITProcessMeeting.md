---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Meetings
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Meetings/Get-MyITProcessMeeting.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-MyITProcessMeeting
---

# Get-MyITProcessMeeting

## SYNOPSIS

Returns list of all meetings

## SYNTAX

### __AllParameterSets

```
Get-MyITProcessMeeting [[-FilterField] <string>] [[-FilterPredicate] <string>]
 [[-FilterCondition] <string>] [[-FilterOperator] <string>] [[-QueryFilter] <hashtable[]>]
 [[-SortField] <string>] [[-SortDirection] <string>] [[-SortingRule] <hashtable[]>] [[-Page] <long>]
 [[-PageSize] <long>] [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-MipMeeting

## DESCRIPTION

The Get-MyITProcessMeeting cmdlet invokes the GET method of the /public-api/v1/meetings endpoint (Returns list of all meetings)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-MyITProcessMeeting
```

Returns the result of the /public-api/v1/meetings endpoint

### EXAMPLE 2

```powershell
Get-MyITProcessMeeting -Page 2 -PageSize 10
```

Returns the second page of 10 items from the /public-api/v1/meetings endpoint

### EXAMPLE 3

```powershell
Get-MyITProcessMeeting -FilterField 'id' -FilterPredicate contains -FilterCondition 'Example'
```

Returns the items of the /public-api/v1/meetings endpoint whose id contains 'Example'

### EXAMPLE 4

```powershell
Get-MyITProcessMeeting -SortField 'id' -SortDirection desc
```

Returns the items of the /public-api/v1/meetings endpoint sorted by id in descending order

### EXAMPLE 5

```powershell
Get-MyITProcessMeeting -AllResults
```

Returns every item from the /public-api/v1/meetings endpoint by requesting every page of the results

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

### -FilterCondition

The value to compare the field with

```yaml
Type: System.String
DefaultValue: ''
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

### -FilterField

Filter by a field of the returned items

Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

Used with -FilterPredicate & -FilterCondition

Allowed values:
'id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName'

```yaml
Type: System.String
DefaultValue: ''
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
- Name: (All)
  Position: 3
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

Defines the page number to return

Default value: 1

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 8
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
- Name: (All)
  Position: 9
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
- Name: (All)
  Position: 4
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
- Name: (All)
  Position: 6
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
'id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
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
- Name: (All)
  Position: 7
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

Endpoint : GET /public-api/v1/meetings


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Meetings/Get-MyITProcessMeeting.html)
