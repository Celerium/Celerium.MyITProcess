---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessModuleSettings.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-MyITProcessModuleSettings
---

# Get-MyITProcessModuleSettings

## SYNOPSIS

Gets the saved MyITProcess configuration settings

## SYNTAX

### Index (Default)

```
Get-MyITProcessModuleSettings [[-MyITProcessConfigPath] <string>]
 [[-MyITProcessConfigFile] <string>] [-OpenConfigFile] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-MipModuleSettings

## DESCRIPTION

The Get-MyITProcessModuleSettings cmdlet gets the saved MyITProcess configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.MyITProcess

## EXAMPLES

### EXAMPLE 1

```powershell
Get-MyITProcessModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-MyITProcessModuleSettings

The default location of the MyITProcess configuration file is:
    $env:USERPROFILE\Celerium.MyITProcess\config.psd1

### EXAMPLE 2

```powershell
Get-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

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

### -OpenConfigFile

Opens the MyITProcess configuration file

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- OpenConfFile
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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessModuleSettings.html)
