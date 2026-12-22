<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-MyITProcessModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Import, Get, & Remove MyITProcessModuleSettings functions

.DESCRIPTION
    Pester tests for the module settings functions

    The SecureString encryption cmdlets are mocked so that the tests behave the same on
    Windows, Linux, & macOS. A real DPAPI round trip is only tested on Windows

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.MyITProcess',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.MyITProcess_Test_$([guid]::NewGuid().ToString('N'))"
}

AfterAll {
    if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Remove-MyITProcessAPIKey -WarningAction SilentlyContinue
        Remove-MyITProcessBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-token' -AsPlainText -Force
        }
    }

    Context "[ Export-MyITProcessModuleSettings ] testing function" {

        It "Throws when the required settings are not set" {
            { Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*not set*'
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Should export successfully" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue
            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & no plain text API key" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey 'plain-text-token'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.MyITProcessModuleBaseUri                | Should -Be 'https://api.example.org'
            $ConfigFile.MyITProcessModuleBaseUriComplete        | Should -Be 'https://api.example.org/public-api/v1'
            $ConfigFile.MyITProcessModuleApiKey                 | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.MyITProcessModuleJSONConversionDepth    | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'plain-text-token'
        }

        It "Uses a custom configuration file name" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -MyITProcessConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "[ Get-MyITProcessModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath | Should -BeNullOrEmpty
        }

        It "Returns the stored configuration" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath).MyITProcessModuleBaseUri | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Import-MyITProcessModuleSettings ] testing function" {

        It "No configuration should populate baseline variables (user agent, JSON depth, & default base uri)" {
            Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath
            $MyITProcessModuleUserAgent | Should -Match '^Celerium.MyITProcess/'
            $MyITProcessModuleJSONConversionDepth | Should -Be 100
            Get-MyITProcessBaseURI | Should -Be 'https://reporting.live.myitprocess.com'
            Get-MyITProcessAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Converts the base uri of a 1.x configuration file" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value "@{ MyITProcessModuleBaseUri = 'https://reporting.live.myitprocess.com/public-api/v1'; MyITProcessModuleApiKey = '' }"
            Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath
            Get-MyITProcessBaseURI | Should -Be 'https://reporting.live.myitprocess.com'
            Get-MyITProcessBaseURI -AndApiUri | Should -Be 'https://reporting.live.myitprocess.com/public-api/v1'
        }

        It "Imports the stored configuration" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-MyITProcessAPIKey
            Remove-MyITProcessBaseURI
            Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath

            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'restored-token'
        }

        It "Saved configuration session should NOT contain temp variables" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue
            Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath
            Get-Variable -Name 'TempConfig' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value 'this is not a data file'
            Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningVariable importWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
        }

        It "Uses the environment variables" {
            $SavedBase  = $env:MYITPROCESS_BASE_URI
            $SavedKey   = $env:MYITPROCESS_API_KEY
            try {
                $env:MYITPROCESS_BASE_URI   = 'https://env.example.org/'
                $env:MYITPROCESS_API_KEY    = 'env-key'
                Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath

                Get-MyITProcessBaseURI | Should -Be 'https://env.example.org'
                Get-MyITProcessAPIKey -AsPlainText | Should -Be 'env-key'
            }
            finally {
                $env:MYITPROCESS_BASE_URI   = $SavedBase
                $env:MYITPROCESS_API_KEY    = $SavedKey
            }
        }

        It "Should have the alias [ Import-MipModuleSettings ]" {
            (Get-Alias -Name 'Import-MipModuleSettings').ResolvedCommandName | Should -Be 'Import-MyITProcessModuleSettings'
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Import-MyITProcessModuleSettings -MyITProcessConfPath $ExportPath -MyITProcessConfFile 'config.psd1' } | Should -Not -Throw
        }

        It "Warns when the base uri environment variable is not valid" {
            $SavedBase = $env:MYITPROCESS_BASE_URI
            try {
                $env:MYITPROCESS_BASE_URI = 'http://insecure.example.org'
                Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningVariable envWarning -WarningAction SilentlyContinue
                $EnvWarning | Should -Not -BeNullOrEmpty
                # The invalid value is not used, the default base uri is used instead
                Get-MyITProcessBaseURI -WarningAction SilentlyContinue | Should -Be 'https://reporting.live.myitprocess.com'
            }
            finally { $env:MYITPROCESS_BASE_URI = $SavedBase }
        }

    }

    Context "[ Remove-MyITProcessModuleSettings ] testing function" {

        It "Warns when the configuration folder does not exist" {
            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WhatIf
            Test-Path -Path $ExportPath | Should -BeTrue
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-MyITProcessAPIKey -ModuleName $ModuleName { }
            Mock Remove-MyITProcessBaseURI -ModuleName $ModuleName { }

            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-MyITProcessAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-MyITProcessBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-MyITProcessAPIKey -ModuleName $ModuleName { }
            Mock Remove-MyITProcessBaseURI -ModuleName $ModuleName { }

            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-MyITProcessAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-MyITProcessBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Removes the configuration folder" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath | Out-Null
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Removes the module variables with -AndVariables" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey '12345'
            New-Item -Path $ExportPath -ItemType Directory -Force > $null

            Remove-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -AndVariables | Out-Null

            Get-MyITProcessBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-MyITProcessAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Remove-MyITProcessAPIKey -WarningAction SilentlyContinue
        Remove-MyITProcessBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    }

    It "Encrypts & restores the API key without mocks" {
        Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
        Add-MyITProcessAPIKey -ApiKey 'dpapi-token'

        Export-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath -WarningAction SilentlyContinue
        Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-token'

        Remove-MyITProcessAPIKey
        Remove-MyITProcessBaseURI
        Import-MyITProcessModuleSettings -MyITProcessConfigPath $ExportPath

        Get-MyITProcessAPIKey -AsPlainText | Should -Be 'dpapi-token'
        Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
    }

}
