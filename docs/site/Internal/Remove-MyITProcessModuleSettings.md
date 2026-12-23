---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessModuleSettings.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-MyITProcessModuleSettings
---

# Remove-MyITProcessModuleSettings

## SYNOPSIS

Removes the stored MyITProcess configuration folder

## SYNTAX

### Destroy (Default)

```
Remove-MyITProcessModuleSettings [[-MyITProcessConfigPath] <string>] [-AndVariables] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-MipModuleSettings

## DESCRIPTION

The Remove-MyITProcessModuleSettings cmdlet removes the MyITProcess folder and its files
This cmdlet also has the option to remove sensitive MyITProcess variables as well

By default configuration files are stored in the following location and will be removed:
    $env:USERPROFILE\Celerium.MyITProcess

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-MyITProcessModuleSettings
```

Checks to see if the default configuration folder exists and removes it if it does

The default location of the MyITProcess configuration folder is:
    $env:USERPROFILE\Celerium.MyITProcess

### EXAMPLE 2

```powershell
Remove-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -AndVariables
```

Checks to see if the defined configuration folder exists and removes it if it does
If sensitive MyITProcess variables exist then they are removed as well

The location of the MyITProcess configuration folder in this example is:
    C:\Celerium.MyITProcess

## PARAMETERS

### -AndVariables

Define if sensitive MyITProcess variables should be removed as well

By default the variables are not removed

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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -MyITProcessConfigPath

Define the location of the MyITProcess configuration folder

By default the configuration folder is located at:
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessModuleSettings.html)
