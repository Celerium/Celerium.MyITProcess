function Remove-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Removes the API key from the global variable

    .DESCRIPTION
        The Remove-MyITProcessAPIKey cmdlet removes the API key
        from the global variable

    .EXAMPLE
        Remove-MyITProcessAPIKey

        Removes the API key from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipApiKey')]
    Param ()

    begin {}

    process {

        if ([bool]$MyITProcessModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('MyITProcessModuleApiKey')) {
                Remove-Variable -Name 'MyITProcessModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The MyITProcess API key is not set. Nothing to remove" }

    }

    end {}

}
