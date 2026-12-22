function Remove-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Removes the stored MyITProcess configuration folder

    .DESCRIPTION
        The Remove-MyITProcessModuleSettings cmdlet removes the MyITProcess folder and its files
        This cmdlet also has the option to remove sensitive MyITProcess variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigPath
        Define the location of the MyITProcess configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER AndVariables
        Define if sensitive MyITProcess variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-MyITProcessModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the MyITProcess configuration folder is:
            $env:USERPROFILE\Celerium.MyITProcess

    .EXAMPLE
        Remove-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive MyITProcess variables exist then they are removed as well

        The location of the MyITProcess configuration folder in this example is:
            C:\Celerium.MyITProcess

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $MyITProcessConfigPath)  {

            if ($PSCmdlet.ShouldProcess($MyITProcessConfigPath, 'Remove the Celerium.MyITProcess configuration folder')) {

                try {
                    Remove-Item -Path $MyITProcessConfigPath -Recurse -Force -ErrorAction Stop
                }
                catch {
                    Write-Error "The Celerium.MyITProcess configuration folder could not be removed from [ $MyITProcessConfigPath ]: $($_.Exception.Message)"
                    return
                }

                if ($AndVariables) {
                    Remove-MyITProcessAPIKey
                    Remove-MyITProcessBaseURI
                }

                if (!(Test-Path $MyITProcessConfigPath)) {
                    Write-Output "The Celerium.MyITProcess configuration folder has been removed successfully from [ $MyITProcessConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.MyITProcess configuration folder could not be removed from [ $MyITProcessConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $MyITProcessConfigPath ]"
        }

    }

    end {}

}