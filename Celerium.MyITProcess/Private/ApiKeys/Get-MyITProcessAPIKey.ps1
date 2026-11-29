function Get-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Gets the MyITProcess API key

    .DESCRIPTION
        The Get-MyITProcessAPIKey cmdlet gets the MyITProcess API key from
        the global variable

        By default the API key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API key in plain text

    .EXAMPLE
        Get-MyITProcessAPIKey

        Gets the API key and returns it as a SecureString

    .EXAMPLE
        Get-MyITProcessAPIKey -AsPlainText

        Gets the API key and returns it as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipApiKey')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($MyITProcessModuleApiKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($MyITProcessModuleApiKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $MyITProcessModuleApiKey }

            }
            else { Write-Warning "The MyITProcess API key is not set. Run Add-MyITProcessAPIKey to set the API key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
