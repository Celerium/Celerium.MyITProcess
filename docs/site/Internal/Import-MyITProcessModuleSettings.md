---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Import-MyITProcessModuleSettings.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-MyITProcessModuleSettings
---

# Import-MyITProcessModuleSettings

## SYNOPSIS

Imports the MyITProcess BaseURI, API, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-MyITProcessModuleSettings [[-MyITProcessConfigPath] <string>]
 [[-MyITProcessConfigFile] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Import-MipModuleSettings

## DESCRIPTION

The Import-MyITProcessModuleSettings cmdlet imports the MyITProcess BaseURI, API, & JSON configuration
information stored in the MyITProcess configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.MyITProcess

The MYITPROCESS_BASE_URI & MYITPROCESS_API_KEY environment variables are also supported
and take precedence over the values stored in the configuration file

When no base URI is defined the default base URI (https://reporting.live.myitprocess.com) is used

## EXAMPLES

### EXAMPLE 1

```powershell
Import-MyITProcessModuleSettings
```

Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the MyITProcess configuration file is:
    $env:USERPROFILE\Celerium.MyITProcess\config.psd1

### EXAMPLE 2

```powershell
Import-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the MyITProcess configuration file in this example is:
    C:\Celerium.MyITProcess\MyConfig.psd1

## PARAMETERS

### -MyITProcessConfigFile

Define the name of the MyITProcess configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- MyITProcessConfFile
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

### -MyITProcessConfigPath

Define the location to store the MyITProcess configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.MyITProcess

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) )
SupportsWildcards: false
Aliases:
- MyITProcessConfPath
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

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Import-MyITProcessModuleSettings.html)
