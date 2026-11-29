<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-MyITProcessAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-MyITProcessAPIKey, Get-MyITProcessAPIKey, & Remove-MyITProcessAPIKey functions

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

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-MyITProcessAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-MyITProcessAPIKey ] testing function" {

        It "Should have the alias [ <_> ]" -ForEach @('Set-MyITProcessAPIKey', 'Add-MipApiKey', 'Set-MipApiKey') {
            (Get-Alias -Name $_).ResolvedCommandName | Should -Be 'Add-MyITProcessAPIKey'
        }

        It "Stores the API key as a SecureString" {
            Add-MyITProcessAPIKey -ApiKey 'key123'
            Get-MyITProcessAPIKey | Should -BeOfType [System.Security.SecureString]
            $MyITProcessModuleApiKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Pipeline - [ -ApiKey ] should return a secure string" {
            'key123' | Add-MyITProcessAPIKey
            Get-MyITProcessAPIKey | Should -BeOfType [System.Security.SecureString]
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'key123'
        }

        It "Should accept the API key by position" {
            Add-MyITProcessAPIKey 'key123'
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'key123'
        }

        It "Should accept a SecureString API key" {
            $Secure = ConvertTo-SecureString 'secure123' -AsPlainText -Force
            Add-MyITProcessAPIKey -ApiKeySecureString $Secure
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'secure123'
        }

        It "Prompts for the API key when none is provided" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted' -AsPlainText -Force }
            Add-MyITProcessAPIKey
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'prompted'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Replaces an existing API key" {
            Add-MyITProcessAPIKey -ApiKey 'first'
            Add-MyITProcessAPIKey -ApiKey 'second'
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'second'
        }

    }

    Context "[ Get-MyITProcessAPIKey ] testing function" {

        It "If the API key is empty it should throw a warning" {
            Get-MyITProcessAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Parameter - returns the API key as a SecureString by default" {
            Add-MyITProcessAPIKey -ApiKey 'key123'
            Get-MyITProcessAPIKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Using [ -AsPlainText ] should return the API key as a string" {
            Add-MyITProcessAPIKey -ApiKey 'key123'
            Get-MyITProcessAPIKey -AsPlainText | Should -BeOfType [string]
            Get-MyITProcessAPIKey -AsPlainText | Should -BeExactly 'key123'
        }

        It "Should have the alias [ Get-MipApiKey ]" {
            (Get-Alias -Name 'Get-MipApiKey').ResolvedCommandName | Should -Be 'Get-MyITProcessAPIKey'
        }

    }

    Context "[ Remove-MyITProcessAPIKey ] testing function" {

        It "Running [ Remove-MyITProcessAPIKey ] should remove the API key variable" {
            Add-MyITProcessAPIKey -ApiKey 'key123'
            Remove-MyITProcessAPIKey
            Get-MyITProcessAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name MyITProcessModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "If the [ MyITProcessModuleApiKey ] is already empty a warning should be thrown" {
            Remove-MyITProcessAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-MyITProcessAPIKey -ApiKey 'key123'
            Remove-MyITProcessAPIKey -WhatIf
            Get-MyITProcessAPIKey -AsPlainText | Should -Be 'key123'
        }

    }

}
