<#
.NOTES
    Copyright 1990-2025 Celerium

    NAME: Get-MyITProcessUriParameter.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Get-MyITProcessUriParameter function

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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] parameter filtering" {

        It "Removes common parameters & module switches" {
            $Bound = @{ Limit = 10; Verbose = $true; Debug = $true; ErrorAction = 'Stop'; AllResults = $true; Raw = $true; WhatIf = $true }
            $Result = Get-MyITProcessUriParameter -BoundParameter $Bound
            $Result.Keys | Should -Be @('limit')
        }

        It "Removes excluded parameters" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ RecommendationId = '1'; Limit = 10 } -Exclude 'RecommendationId'
            $Result.Keys | Should -Not -Contain 'recommendationId'
            $Result.Limit | Should -Be 10
        }

        It "Lowercases the first letter of PascalCase parameters to match the API name" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ Page = 2; PageSize = 5 }
            ($Result.Keys | Sort-Object) -join ',' | Should -BeExactly 'page,pageSize'
            $Result.page | Should -Be 2
        }

        It "Adds page 1 when only the page size is defined (MyITProcess ignores pageSize without page)" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ PageSize = 5 }
            $Result.page | Should -Be 1
            $Result.pageSize | Should -Be 5
        }

        It "Maps renamed parameters to the API name" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ TypeFilter = 'windows' } -NameMap @{ TypeFilter = 'type' }
            $Result.Keys | Should -Contain 'type'
            $Result.Keys | Should -Not -Contain 'typeFilter'
        }

        It "Returns an empty hashtable when nothing is left" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ Verbose = $true }
            $Result | Should -BeOfType [hashtable]
            $Result.Count | Should -Be 0
        }

    }

    Context "[ $CommandName ] query filters & sorting rules" {

        It "Converts the filter parameters to one query filter" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ FilterField = 'name'; FilterPredicate = 'contains'; FilterCondition = 'Celerium'; FilterOperator = 'or' }
            $Result.Keys | Should -Be @('queryFilters')
            @($Result.queryFilters).Count | Should -Be 1
            @($Result.queryFilters)[0].Keys -join ',' | Should -BeExactly 'field,predicate,condition,operator'
            @($Result.queryFilters)[0].field | Should -Be 'name'
            @($Result.queryFilters)[0].predicate | Should -Be 'contains'
            @($Result.queryFilters)[0].condition | Should -Be 'Celerium'
            @($Result.queryFilters)[0].operator | Should -Be 'or'
        }

        It "Uses the equal predicate by default" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ FilterField = 'id'; FilterCondition = '5' }
            @($Result.queryFilters)[0].predicate | Should -Be 'equal'
            @($Result.queryFilters)[0].Contains('operator') | Should -BeFalse
        }

        It "Adds the -QueryFilter hashtables after the filter parameters" {
            $Bound = @{
                FilterField = 'name'; FilterCondition = 'a'
                QueryFilter = @( @{ condition = 'true'; field = 'isActive'; predicate = 'equal'; operator = 'and' } )
            }
            $Result = Get-MyITProcessUriParameter -BoundParameter $Bound
            @($Result.queryFilters).Count | Should -Be 2
            @($Result.queryFilters)[1].Keys -join ',' | Should -BeExactly 'field,predicate,condition,operator'
            @($Result.queryFilters)[1].field | Should -Be 'isActive'
        }

        It "Throws when a filter parameter is used without -FilterField" {
            { Get-MyITProcessUriParameter -BoundParameter @{ FilterCondition = 'a' } } | Should -Throw '*FilterField*'
        }

        It "Throws when a -QueryFilter hashtable has no field" {
            { Get-MyITProcessUriParameter -BoundParameter @{ QueryFilter = @( @{ condition = 'a' } ) } } | Should -Throw '*field*'
        }

        It "Converts the sort parameters to a sorting rule" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ SortField = 'name'; SortDirection = 'desc'; SortingRule = @( @{ direction = 'asc'; field = 'id' } ) }
            @($Result.sortingRules).Count | Should -Be 2
            @($Result.sortingRules)[0].field | Should -Be 'name'
            @($Result.sortingRules)[0].direction | Should -Be 'desc'
            @($Result.sortingRules)[1].Keys -join ',' | Should -BeExactly 'field,direction'
        }

        It "Uses the asc direction when no direction is defined (MyITProcess requires it)" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ SortField = 'name'; SortingRule = @( @{ field = 'id' } ) }
            @($Result.sortingRules)[0].direction | Should -Be 'asc'
            @($Result.sortingRules)[1].Keys -join ',' | Should -BeExactly 'field,direction'
            @($Result.sortingRules)[1].direction | Should -Be 'asc'
        }

        It "Throws when -SortDirection is used without -SortField" {
            { Get-MyITProcessUriParameter -BoundParameter @{ SortDirection = 'asc' } } | Should -Throw '*SortField*'
        }

        It "Sends the query objects as repeated JSON query parameters" {
            $Result = Get-MyITProcessUriParameter -BoundParameter @{ FilterField = 'name'; FilterPredicate = 'equal'; FilterCondition = 'a'; SortField = 'id' }
            $Query  = [System.Uri]::UnescapeDataString( (ConvertTo-MyITProcessQueryString -UriFilter $Result) )
            $Query | Should -BeExactly 'queryFilters={"field":"name","predicate":"equal","condition":"a"}&sortingRules={"field":"id","direction":"asc"}'
        }

    }

}
