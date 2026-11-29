function Get-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Gets the saved MyITProcess configuration settings

    .DESCRIPTION
        The Get-MyITProcessModuleSettings cmdlet gets the saved MyITProcess configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigPath
        Define the location to store the MyITProcess configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigFile
        Define the name of the MyITProcess configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the MyITProcess configuration file

    .EXAMPLE
        Get-MyITProcessModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-MyITProcessModuleSettings

        The default location of the MyITProcess configuration file is:
            $env:USERPROFILE\Celerium.MyITProcess\config.psd1

    .EXAMPLE
        Get-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the MyITProcess configuration file in this example is:
            C:\Celerium.MyITProcess\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [Alias('MyITProcessConfFile')]
        [string]$MyITProcessConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $MyITProcessConfig = Join-Path -Path $MyITProcessConfigPath -ChildPath $MyITProcessConfigFile
    }

    process {

        if (Test-Path -Path $MyITProcessConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $MyITProcessConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $MyITProcessConfigPath -Filename $MyITProcessConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $MyITProcessConfig ]"
        }

    }

    end {}

}