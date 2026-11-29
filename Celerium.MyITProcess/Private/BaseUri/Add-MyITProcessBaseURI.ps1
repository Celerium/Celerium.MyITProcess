function Add-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the MyITProcess API connection

    .DESCRIPTION
        The Add-MyITProcessBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme and host of the URL are kept, the API paths such as
        /public-api/v1/clients are added by each function. This means the base URI
        of the 1.x versions of the module (https://reporting.live.myitprocess.com/public-api/v1)
        is also accepted

    .PARAMETER BaseURI
        Sets the base URI for the MyITProcess API connection

        The URL must use https

        Default value: https://reporting.live.myitprocess.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US'

        US = https://reporting.live.myitprocess.com

    .EXAMPLE
        Add-MyITProcessBaseURI

        The base URI will use https://reporting.live.myitprocess.com

    .EXAMPLE
        Add-MyITProcessBaseURI -DataCenter US

        The base URI will use https://reporting.live.myitprocess.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-MyITProcessBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Add-MipBaseURI', 'Set-MipBaseURI', 'Set-MyITProcessBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://reporting.live.myitprocess.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://reporting.live.myitprocess.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://reporting.live.myitprocess.com"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Authority)

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'MyITProcessModuleBaseUri'          -Value $NormalizedUri                       -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'MyITProcessModuleBaseUriComplete'  -Value ($NormalizedUri + '/public-api/v1')  -Option ReadOnly -Scope Global -Force

    }

    end {}

}
