---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessBaseURI.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-MyITProcessBaseURI
---

# Add-MyITProcessBaseURI

## SYNOPSIS

Sets the base URI for the MyITProcess API connection

## SYNTAX

### CustomUri (Default)

```
Add-MyITProcessBaseURI [[-BaseURI] <string>] [<CommonParameters>]
```

### DataCenter

```
Add-MyITProcessBaseURI -DataCenter <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Add-MipBaseURI
  - Set-MipBaseURI
  - Set-MyITProcessBaseURI

## DESCRIPTION

The Add-MyITProcessBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

Only the scheme and host of the URL are kept, the API paths such as
/public-api/v1/clients are added by each function.
This means the base URI
of the 1.x versions of the module (https://reporting.live.myitprocess.com/public-api/v1)
is also accepted

## EXAMPLES

### EXAMPLE 1

```powershell
Add-MyITProcessBaseURI
```

The base URI will use https://reporting.live.myitprocess.com

### EXAMPLE 2

```powershell
Add-MyITProcessBaseURI -DataCenter US
```

The base URI will use https://reporting.live.myitprocess.com

### EXAMPLE 3

```powershell
'https://myapi.gateway.celerium.org' | Add-MyITProcessBaseURI
```

The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

## PARAMETERS

### -BaseURI

Sets the base URI for the MyITProcess API connection

The URL must use https

Default value: https://reporting.live.myitprocess.com

```yaml
Type: System.String
DefaultValue: https://reporting.live.myitprocess.com
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: CustomUri
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DataCenter

Defines the data center to use, which sets a predefined base URI

Allowed values:
'US'

US = https://reporting.live.myitprocess.com

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DataCenter
  Position: Named
  IsRequired: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessBaseURI.html)
