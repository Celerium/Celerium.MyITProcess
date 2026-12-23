---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Invoke-MyITProcessRequest.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-MyITProcessRequest
---

# Invoke-MyITProcessRequest

## SYNOPSIS

Makes an API request to the MyITProcess API

## SYNTAX

### __AllParameterSets

```
Invoke-MyITProcessRequest [[-Method] <string>] [-ResourceURI] <string> [[-UriFilter] <hashtable>]
 [[-MultiValueParameter] <string[]>] [[-Headers] <hashtable>] [[-Data] <Object>]
 [[-OutFile] <string>] [-AllResults] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Invoke-MyITProcessRequest cmdlet invokes an API request to the MyITProcess API

This is an internal function that is used by all public functions

GET requests are read-only.
Any request that is not a GET request is a write request.
Write requests are never retried

By default only the data of a response is returned, such as the items of a paged response.
Use -Raw to return the full response (page, pageSize, totalCount, & items)

MyITProcess allows 50 requests per minute, a rate limited (429) GET request is retried

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-MyITProcessRequest -Method GET -ResourceURI '/public-api/v1/clients' -UriFilter @{ page = 1; pageSize = 10 }
```

Invoke a rest method against the defined resource using the provided query parameters

### EXAMPLE 2

```powershell
Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -AllResults
```

Returns every client by requesting every page of the results

### EXAMPLE 3

```powershell
Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/12345/bandwidth' -Data @{ pauseWhileMetered = $true }
```

Sends a write request with a JSON body

## PARAMETERS

### -AllResults

Returns all items from an endpoint by requesting every page (page & pageSize) of the results

When pageSize is not defined 100 items (the maximum) are requested with each page

Ignored for write requests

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

### -Data

Optional object to send as the JSON request body

A string is sent as is and must already be JSON, any other object is converted to JSON

```yaml
Type: System.Object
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

### -Headers

Hashtable of additional request headers

The MITP-API-KEY header cannot be overwritten

```yaml
Type: System.Collections.Hashtable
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

### -Method

Defines the type of API method to use

Allowed values:
'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

```yaml
Type: System.String
DefaultValue: GET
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
  Position: 3
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -OutFile

Saves the response to the defined file instead of returning it, used by endpoints that
return binary data such as screenshots

The file object is returned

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

### -Raw

Returns the full API response object (page, pageSize, totalCount, & items) instead of only the items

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

### -ResourceURI

Defines the resource uri (url) path to use when creating the API call

The path is appended to the base URI defined by Add-MyITProcessBaseURI

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -UriFilter

Hashtable of query string parameters to append to the resource uri

Arrays are sent as comma separated lists, dates are converted to UTC,
booleans are sent as lowercase true\false values, and hashtables are sent as JSON.
An array of hashtables (such as queryFilters & sortingRules) is sent as repeated
key\value pairs with one JSON object each

```yaml
Type: System.Collections.Hashtable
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

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Invoke-MyITProcessRequest.html)
