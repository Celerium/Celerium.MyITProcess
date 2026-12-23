---
document type: cmdlet
external help file: Celerium.MyITProcess-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.MyITProcess/site/Internal/Export-MyITProcessModuleSettings.html
Locale: en-US
Module Name: Celerium.MyITProcess
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-MyITProcessModuleSettings
---

# Export-MyITProcessModuleSettings

## SYNOPSIS

Exports the MyITProcess BaseURI, API, & JSON configuration information to file

## SYNTAX

### Set (Default)

```
Export-MyITProcessModuleSettings [[-MyITProcessConfigPath] <string>]
 [[-MyITProcessConfigFile] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Export-MipModuleSettings

## DESCRIPTION

The Export-MyITProcessModuleSettings cmdlet exports the MyITProcess BaseURI, API, & JSON configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the MYITPROCESS_BASE_URI
& MYITPROCESS_API_KEY environment variables or a secret store instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-MyITProcessModuleSettings
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's MyITProcess configuration file located at:
    $env:USERPROFILE\Celerium.MyITProcess\config.psd1

### EXAMPLE 2

```powershell
Export-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's MyITProcess configuration file located at:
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

- [](https://celerium.github.io/Celerium.MyITProcess/site/Internal/Export-MyITProcessModuleSettings.html)
