---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Test-MyITProcessAPIKey.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-MyITProcessAPIKey
---

# Test-MyITProcessAPIKey

## SYNOPSIS

Test the MyITProcess API key

## SYNTAX

### Test (Default)

```
Test-MyITProcessAPIKey [[-BaseUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Test-MipApiKey

## DESCRIPTION

The Test-MyITProcessAPIKey cmdlet tests the base URI & API key that
are defined by the Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test makes a single GET request to the /public-api/v1/users endpoint that
only asks for one user

A 200 status code means the base URI & API key are valid.
A 401 status code means
the API key was not accepted

## EXAMPLES

### EXAMPLE 1

```powershell
Test-MyITProcessAPIKey
```

Tests the base URI & API key that are defined by the
Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-MyITProcessAPIKey -BaseUri https://myapi.gateway.celerium.org
```

Tests the defined base URI & the API key that was defined by
the Add-MyITProcessAPIKey cmdlet

The full test uri in this example is:
    https://myapi.gateway.celerium.org/public-api/v1/users?page=1&pageSize=1

## PARAMETERS

### -BaseUri

Define the base URI for the MyITProcess API connection
using MyITProcess's URI or a custom URI

By default the value used is the one defined by the
Add-MyITProcessBaseURI function

```yaml
Type: System.String
DefaultValue: $MyITProcessModuleBaseUri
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Test-MyITProcessAPIKey.html)
