function Get-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Shows the MyITProcess base URI

    .DESCRIPTION
        The Get-MyITProcessBaseURI cmdlet shows the MyITProcess base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the default API path (/public-api/v1)

    .EXAMPLE
        Get-MyITProcessBaseURI

        Shows the MyITProcess base URI value defined in the global variable

    .EXAMPLE
        Get-MyITProcessBaseURI -AndApiUri

        Shows the MyITProcess base URI value with the default API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipBaseURI')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$MyITProcessModuleBaseUri) {
            if ($AndApiUri) { $MyITProcessModuleBaseUriComplete }
            else { $MyITProcessModuleBaseUri }
        }
        else { Write-Warning "The MyITProcess base URI is not set. Run Add-MyITProcessBaseURI to set the base URI." }

    }

    end {}

}
