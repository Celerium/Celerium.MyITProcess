function Test-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Test the MyITProcess API key

    .DESCRIPTION
        The Test-MyITProcessAPIKey cmdlet tests the base URI & API key that
        are defined by the Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /public-api/v1/users endpoint that
        only asks for one user

        A 200 status code means the base URI & API key are valid. A 401 status code means
        the API key was not accepted

    .PARAMETER BaseUri
        Define the base URI for the MyITProcess API connection
        using MyITProcess's URI or a custom URI

        By default the value used is the one defined by the
        Add-MyITProcessBaseURI function

    .EXAMPLE
        Test-MyITProcessAPIKey

        Tests the base URI & API key that are defined by the
        Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

    .EXAMPLE
        Test-MyITProcessAPIKey -BaseUri https://myapi.gateway.celerium.org

        Tests the defined base URI & the API key that was defined by
        the Add-MyITProcessAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/public-api/v1/users?page=1&pageSize=1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Test-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    [Alias('Test-MipApiKey')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $MyITProcessModuleBaseUri
    )

    begin { $ResourceUri = '/public-api/v1/users?page=1&pageSize=1' }

    process {

        $ApiKey = Get-MyITProcessAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API key are not set. Please run the Add-MyITProcessAPIKey & Add-MyITProcessBaseURI cmdlets before running this function"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + $ResourceUri
        Write-Verbose "Testing API key against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Headers = @{
                'MITP-API-KEY'  = $ApiKey
                'Accept'        = 'application/json'
            }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $MyITProcessModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
