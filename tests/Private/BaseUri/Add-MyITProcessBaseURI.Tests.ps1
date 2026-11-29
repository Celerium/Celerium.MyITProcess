<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-MyITProcessBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-MyITProcessBaseURI, Get-MyITProcessBaseURI, & Remove-MyITProcessBaseURI functions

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
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing the base uri functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-MyITProcessBaseURI -WarningAction SilentlyContinue
    }

    Context "[ Add-MyITProcessBaseURI ] testing function" {

        It "Should have the alias [ <_> ]" -ForEach @('Set-MyITProcessBaseURI', 'Add-MipBaseURI', 'Set-MipBaseURI') {
            (Get-Alias -Name $_).ResolvedCommandName | Should -Be 'Add-MyITProcessBaseURI'
        }

        It "The URI should be a string without a trailing forward slash" {
            Add-MyITProcessBaseURI
            Get-MyITProcessBaseURI | Should -BeOfType [string]
            Get-MyITProcessBaseURI | Should -Not -Match '/$'
        }

        It "Uses https://reporting.live.myitprocess.com by default" {
            Add-MyITProcessBaseURI
            Get-MyITProcessBaseURI | Should -Be 'https://reporting.live.myitprocess.com'
        }

        It "Uses the US data center" {
            Add-MyITProcessBaseURI -DataCenter US
            Get-MyITProcessBaseURI | Should -Be 'https://reporting.live.myitprocess.com'
        }

        It "Accepts the base uri of the 1.x module versions" {
            Add-MyITProcessBaseURI -BaseURI 'https://reporting.live.myitprocess.com/public-api/v1'
            Get-MyITProcessBaseURI | Should -Be 'https://reporting.live.myitprocess.com'
        }

        It "Sets the base uri" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
        }

        It "Should accept a value from the pipeline" {
            'https://api.example.org' | Add-MyITProcessBaseURI
            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
        }

        It "Removes a trailing slash" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org/'
            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
        }

        It "Only keeps the scheme & host" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org/public-api/v1/clients?page=1'
            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
        }

        It "Rejects an invalid uri <_>" -ForEach 'http://api.example.org', 'api.example.org', 'ftp://api.example.org', 'not a uri' {
            { Add-MyITProcessBaseURI -BaseURI $_ } | Should -Throw '*not valid*'
            Get-MyITProcessBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-MyITProcessBaseURI ] testing function" {

        It "Warns when the base uri is not set" {
            Get-MyITProcessBaseURI -WarningVariable uriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns the complete api uri with -AndApiUri" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Get-MyITProcessBaseURI -AndApiUri | Should -Be 'https://api.example.org/public-api/v1'
        }

    }

    Context "[ Remove-MyITProcessBaseURI ] testing function" {

        It "Removes the base uri" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Remove-MyITProcessBaseURI
            Get-MyITProcessBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-MyITProcessBaseURI -WarningVariable removeWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Remove-MyITProcessBaseURI -WhatIf
            Get-MyITProcessBaseURI | Should -Be 'https://api.example.org'
        }

    }

}
