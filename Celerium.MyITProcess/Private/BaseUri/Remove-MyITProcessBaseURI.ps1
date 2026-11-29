function Remove-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Removes the MyITProcess base URI global variable

    .DESCRIPTION
        The Remove-MyITProcessBaseURI cmdlet removes the MyITProcess base URI from
        the global variable

    .EXAMPLE
        Remove-MyITProcessBaseURI

        Removes the MyITProcess base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipBaseURI')]
    Param ()

    begin {}

    process {

        switch ([bool]$MyITProcessModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('MyITProcessModuleBaseUri')) {
                    Remove-Variable -Name "MyITProcessModuleBaseUri" -Scope Global -Force
                    Remove-Variable -Name "MyITProcessModuleBaseUriComplete" -Scope Global -Force
                }
            }
            $false  { Write-Warning "The MyITProcess base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}