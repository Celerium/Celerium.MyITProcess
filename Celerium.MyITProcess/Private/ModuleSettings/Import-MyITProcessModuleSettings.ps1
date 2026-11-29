function Import-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Imports the MyITProcess BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-MyITProcessModuleSettings cmdlet imports the MyITProcess BaseURI, API, & JSON configuration
        information stored in the MyITProcess configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

        The MYITPROCESS_BASE_URI & MYITPROCESS_API_KEY environment variables are also supported
        and take precedence over the values stored in the configuration file

        When no base URI is defined the default base URI (https://reporting.live.myitprocess.com) is used

    .PARAMETER MyITProcessConfigPath
        Define the location to store the MyITProcess configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigFile
        Define the name of the MyITProcess configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-MyITProcessModuleSettings

        Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the MyITProcess configuration file is:
            $env:USERPROFILE\Celerium.MyITProcess\config.psd1

    .EXAMPLE
        Import-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the MyITProcess configuration file in this example is:
            C:\Celerium.MyITProcess\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Import-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Import-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [Alias('MyITProcessConfFile')]
        [string]$MyITProcessConfigFile = 'config.psd1'
    )

    begin {

        $MyITProcessConfig = Join-Path -Path $MyITProcessConfigPath -ChildPath $MyITProcessConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "MyITProcessModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "MyITProcessModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $MyITProcessConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $MyITProcessConfig -ErrorAction Stop

                # Add-MyITProcessBaseURI also converts the base URI of a 1.x configuration file (.../public-api/v1)
                if ($TempConfig.MyITProcessModuleBaseUri) { Add-MyITProcessBaseURI -BaseURI $TempConfig.MyITProcessModuleBaseUri }

                if ($TempConfig.MyITProcessModuleJSONConversionDepth) {
                    Set-Variable -Name "MyITProcessModuleJSONConversionDepth" -Value ([int]$TempConfig.MyITProcessModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.MyITProcessModuleApiKey) {
                    $ApiKey = ConvertTo-SecureString $TempConfig.MyITProcessModuleApiKey
                    Set-Variable -Name "MyITProcessModuleApiKey" -Value $ApiKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.MyITProcess Module configuration loaded successfully from [ $MyITProcessConfig ]"
            }
            catch {
                Write-Warning "The Celerium.MyITProcess Module configuration at [ $MyITProcessConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $MyITProcessConfig ] run Add-MyITProcessAPIKey & Add-MyITProcessBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:MYITPROCESS_BASE_URI) {
            try { Add-MyITProcessBaseURI -BaseUri $env:MYITPROCESS_BASE_URI }
            catch { Write-Warning "The MYITPROCESS_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:MYITPROCESS_API_KEY) {
            Add-MyITProcessAPIKey -ApiKey $env:MYITPROCESS_API_KEY
        }

        # MyITProcess has a single API host, so the default base URI is used when none is defined
        if (-not (Get-Variable -Name 'MyITProcessModuleBaseUri' -Scope Global -ErrorAction SilentlyContinue)) {
            Add-MyITProcessBaseURI
        }

    }

    end {}

}
