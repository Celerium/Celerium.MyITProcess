<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real MyITProcess API

.DESCRIPTION
    Pester tests that make real GET requests against the MyITProcess API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    the following environment variables are set:

        MYITPROCESS_API_KEY         A MyITProcess API key
        MYITPROCESS_BASE_URI        Optional, by default https://reporting.live.myitprocess.com is used

    Every request is a read-only GET request, no write function is ever called. MyITProcess allows
    50 requests per minute, the tests make about 15 requests. Tests that need data (a recommendation,
    two users, etc.) are skipped when the account does not have any

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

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

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]$env:MYITPROCESS_API_KEY
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if ($env:MYITPROCESS_API_KEY) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment
        if (-not $env:MYITPROCESS_BASE_URI) { Add-MyITProcessBaseURI }

        # Data used by the tests that need an existing item, $null when the account does not have any
        $FirstRecommendation = Get-MyITProcessRecommendation -PageSize 1 | Select-Object -First 1

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

# MyITProcess allows 50 requests per minute, these tests make about 15 GET requests
Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Authentication" {

        It "Test-MyITProcessAPIKey returns a 200 status code" {
            (Test-MyITProcessAPIKey).StatusCode | Should -Be 200
        }

        It "Rejects an invalid API key with a 401 status code" {
            $Saved = Get-MyITProcessAPIKey
            try {
                Add-MyITProcessAPIKey -ApiKey 'invalid'
                { Get-MyITProcessUser -PageSize 1 -WarningAction SilentlyContinue } | Should -Throw '*401*'
            }
            finally { Add-MyITProcessAPIKey -ApiKeySecureString $Saved }
        }

    }

    Context "Endpoints" {

        It "[ <_> ] returns the requested page size & the paging properties with -Raw" -ForEach 'Get-MyITProcessClient', 'Get-MyITProcessFinding', 'Get-MyITProcessInitiative', 'Get-MyITProcessMeeting', 'Get-MyITProcessRecommendation', 'Get-MyITProcessReview', 'Get-MyITProcessUser' {
            $Response = & $_ -PageSize 1 -Raw
            $Response.PSObject.Properties.Name | Should -Contain 'totalCount'
            @($Response.items).Count | Should -BeLessOrEqual 1
            $Response.pageSize | Should -Be 1
        }

        It "Get-MyITProcessReview -OverdueReviews returns the categories up for review" {
            $Response = Get-MyITProcessReview -OverdueReviews -PageSize 1 -Raw
            $Response.PSObject.Properties.Name | Should -Contain 'items'
        }

        It "Get-MyITProcessRecommendation -RecommendationId returns the configurations of a recommendation" {
            if (-not $FirstRecommendation) { Set-ItResult -Skipped -Because 'the account does not have a recommendation'; return }
            $Response = Get-MyITProcessRecommendation -RecommendationId $FirstRecommendation.id -PageSize 5 -Raw
            $Response.PSObject.Properties.Name | Should -Contain 'items'
        }

    }

    Context "Filtering, sorting, & paging" {

        BeforeAll {
            $Users = @(Get-MyITProcessUser -AllResults)
        }

        It "Get-MyITProcessUser -AllResults returns every user" {
            $Total = (Get-MyITProcessUser -PageSize 1 -Raw).totalCount
            $Users.Count | Should -Be $Total
        }

        It "Sorts the results with -SortField & -SortDirection" {
            if ($Users.Count -lt 2) { Set-ItResult -Skipped -Because 'the account has less than 2 users'; return }
            $Ascending  = @(Get-MyITProcessUser -SortField id -SortDirection asc)
            $Descending = @(Get-MyITProcessUser -SortField id -SortDirection desc)
            $Ascending[0].id | Should -Be $Descending[-1].id
            $Ascending[0].id | Should -Not -Be $Descending[0].id
        }

        It "Filters the results with -FilterField, -FilterPredicate, & -FilterCondition" {
            if (-not $Users.Count) { Set-ItResult -Skipped -Because 'the account does not have a user'; return }
            $Filtered = @(Get-MyITProcessUser -FilterField id -FilterPredicate equal -FilterCondition $Users[0].id)
            $Filtered.Count | Should -Be 1
            $Filtered[0].id | Should -Be $Users[0].id
        }

    }

}
