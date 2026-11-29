function Add-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Sets the API key used to authenticate all API calls

    .DESCRIPTION
        The Add-MyITProcessAPIKey cmdlet sets the API key which is used to
        authenticate all API calls made to the MyITProcess API

        The API key is stored in memory as a SecureString & is sent in the
        MITP-API-KEY request header

        MyITProcess API keys are created in MyITProcess
            Account > API Keys

    .PARAMETER ApiKey
        Defines your API key as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the API key which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the API key

    .EXAMPLE
        Add-MyITProcessAPIKey

        Prompts to enter in the API key which will be stored as a SecureString

    .EXAMPLE
        Add-MyITProcessAPIKey -ApiKey '123456789'

        Converts the API key to a SecureString and stores it in a global variable

    .EXAMPLE
        '123456789' | Add-MyITProcessAPIKey

        The API key is passed in from the pipeline

    .EXAMPLE
        Add-MyITProcessAPIKey -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the API key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Add-MipApiKey', 'Set-MipApiKey', 'Set-MyITProcessAPIKey')]
    Param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'MyITProcessModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
