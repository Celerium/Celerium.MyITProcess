<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for every generated public function

.DESCRIPTION
    Pester tests that verify every endpoint in the endpoints.csv file has a public function
    and that each function calls the expected endpoint with the expected method

    Invoke-MyITProcessRequest is mocked in every test, & Invoke-WebRequest is mocked to throw, so
    no real API calls are ever made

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

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName    = (Get-Item -Path $PSCommandPath).Name

    $EndpointData       = Get-TestEndpointData
    $Implemented        = $EndpointData.Implemented

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Mock Invoke-MyITProcessRequest -ModuleName $ModuleName { }
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

    $ModulePath         = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $EndpointData       = Get-TestEndpointData

    $SpecPath           = Get-TestSpecPath
    $Spec               = if ($SpecPath) { Get-Content -Path $SpecPath -Raw | ConvertFrom-Json } else { $null }

    function Get-TestQueryName {
        # Returns the API names of the query parameters of an endpoint in the spec
        param ([string]$Path, [string]$Method)

        $Operation = $Spec.paths.$Path.($Method.ToLowerInvariant())
        foreach ($Parameter in @($Operation.parameters)) {
            if ($Parameter.'$ref') {
                $Name = $Parameter.'$ref' -replace '^#/components/parameters/', ''
                $Parameter = $Spec.components.parameters.$Name
            }
            # The paginationRule object is sent as the page & pageSize query parameters
            if ($Parameter.in -eq 'query' -and $Parameter.name -eq 'paginationRule') { 'page'; 'pageSize' }
            elseif ($Parameter.in -eq 'query') { $Parameter.name }
        }
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Has a function for every endpoint" {
            $EndpointData.NotImplemented.Count | Should -Be 0
            $EndpointData.Implemented.Count | Should -BeGreaterOrEqual 9
        }

        It "Tracks only GET methods (the MyITProcess API is read-only)" {
            $EndpointData.Implemented.httpMethod | Select-Object -Unique | Should -Be 'GET'
        }

        It "Combines endpoints into one function with parameter sets" {
            $Combined = $EndpointData.Implemented | Group-Object { $_.functionName } | Where-Object { $_.Count -gt 1 }
            $Combined.Name | Should -Contain 'Get-MyITProcessRecommendation'
            $Combined.Name | Should -Contain 'Get-MyITProcessReview'
            foreach ($Group in $Combined) { $Group.Group.parameterSet | Should -Contain 'List' }
        }

        It "Exports a function for every tracked function" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in ($EndpointData.Implemented.functionName | Select-Object -Unique)) { $Exported | Should -Contain $Function }
        }

        It "Tracks every other exported function as Internal" {
            $Tracked = $EndpointData.Implemented.functionName
            $Other = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -notin $Tracked }
            foreach ($Function in $Other) { $EndpointData.Internal.Function | Should -Contain $Function }
        }

        It "Has no write endpoints & no endpoints that return binary data" {
            @($EndpointData.Implemented | Where-Object { $_.isWrite }).Count | Should -Be 0
            @($EndpointData.Implemented | Where-Object { $_.isBinary }).Count | Should -Be 0
        }

        It "Uses Get- for GET, New- for POST, Set- for PUT\PATCH, & Remove- for DELETE" {
            $Bad = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function -and -not (
                ($_.Method -eq 'GET' -and $_.Function -like 'Get-*') -or
                ($_.Method -eq 'POST' -and $_.Function -like 'New-*') -or
                ($_.Method -in 'PUT', 'PATCH' -and $_.Function -like 'Set-*') -or
                ($_.Method -eq 'DELETE' -and $_.Function -like 'Remove-*')
            ) }
            $Bad | Should -BeNullOrEmpty
        }

        It "Tracks every endpoint of the spec" {
            if (-not $Spec) { Set-ItResult -Skipped -Because 'the spec was not found in the docs folder'; return }

            $Expected = foreach ($Path in $Spec.paths.PSObject.Properties) { foreach ($Method in $Path.Value.PSObject.Properties.Name) { if ($Method -in 'get', 'post', 'put', 'patch', 'delete', 'head') { "$($Method.ToUpper()) $($Path.Name)" } } }
            $Tracked  = $EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" }
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

    }

    Context "[ <functionName> ] <httpMethod> <endpointUri>" -ForEach $Implemented {

        It "[ <functionName> ] is exported by the module" {
            Get-Command -Name $FunctionName -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "[ <functionName> ] calls the endpoint with the expected request" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -match $PathPattern -and $ResourceURI -notmatch '[{}]'
            }
        }

        It "[ <functionName> ] sends every query parameter of the endpoint & nothing else" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet -All
            if ($IsWrite) { $Parameters.Confirm = $false }

            $ExpectedNames = (@(Get-TestQueryName -Path $EndpointUri -Method $HttpMethod) | Sort-Object) -join ','

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (@($UriFilter.Keys) | Sort-Object) -join ',' -eq $ExpectedNames }
        }

        It "[ <functionName> ] has a -Raw parameter" {
            (Get-Command -Name $FunctionName -Module $ModuleName).Parameters.Keys | Should -Contain 'Raw'
        }

        It "[ <functionName> ] does not send anything with -WhatIf" -Skip:(-not $IsWrite) {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet

            & $FunctionName @Parameters -WhatIf > $null

            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $ModuleName ] behavior" {

        It "Passes -AllResults to the request & requests the maximum page size" {
            Get-MyITProcessClient -AllResults > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $AllResults -eq $true -and $UriFilter['pageSize'] -eq 100 }
        }

        It "Uses the defined page size with -AllResults" {
            Get-MyITProcessClient -AllResults -PageSize 50 > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['pageSize'] -eq 50 }
        }

        It "Sends -Page & -PageSize as page & pageSize" {
            Get-MyITProcessClient -Page 2 -PageSize 10 > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter['page'] -eq 2 -and $UriFilter['pageSize'] -eq 10 -and $UriFilter.Count -eq 2
            }
        }

        It "Rejects a page size above the maximum of 100" {
            { Get-MyITProcessClient -PageSize 101 } | Should -Throw
        }

        It "Passes -Raw to the request" {
            Get-MyITProcessClient -Raw > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Raw -eq $true }
        }

        It "Sends nothing but the resource when no parameter is used" {
            Get-MyITProcessUser > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/users' -and $UriFilter.Count -eq 0 -and $Method -eq 'GET' }
        }

        It "Sends the filter parameters as one query filter" {
            Get-MyITProcessClient -FilterField name -FilterPredicate contains -FilterCondition 'Celerium' > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                @($UriFilter['queryFilters']).Count -eq 1 -and @($UriFilter['queryFilters'])[0].field -eq 'name' -and
                @($UriFilter['queryFilters'])[0].predicate -eq 'contains' -and @($UriFilter['queryFilters'])[0].condition -eq 'Celerium'
            }
        }

        It "Sends more than one query filter with -QueryFilter" {
            Get-MyITProcessClient -QueryFilter @{ field = 'name'; predicate = 'contains'; condition = 'a' }, @{ field = 'isActive'; predicate = 'equal'; condition = 'true'; operator = 'and' } > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { @($UriFilter['queryFilters']).Count -eq 2 }
        }

        It "Sends the sort parameters as a sorting rule" {
            Get-MyITProcessClient -SortField name -SortDirection desc > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                @($UriFilter['sortingRules']).Count -eq 1 -and @($UriFilter['sortingRules'])[0].field -eq 'name' -and @($UriFilter['sortingRules'])[0].direction -eq 'desc'
            }
        }

        It "Only accepts the fields of the response items for -FilterField & -SortField" {
            { Get-MyITProcessClient -FilterField 'notAField' -FilterCondition 'a' } | Should -Throw
            { Get-MyITProcessClient -SortField 'notAField' } | Should -Throw
            (Get-Command -Name Get-MyITProcessMeeting).Parameters['FilterField'].Attributes.ValidValues | Should -Contain 'client.name'
        }

        It "Lists the reviews or the overdue review categories with Get-MyITProcessReview" {
            Get-MyITProcessReview > $null
            Get-MyITProcessReview -OverdueReviews > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/reviews' }
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/reviews/categories/overdue' -and $UriFilter.Count -eq 0 }
        }

        It "Lists the recommendations or the configurations of a recommendation with Get-MyITProcessRecommendation" {
            Get-MyITProcessRecommendation > $null
            Get-MyITProcessRecommendation -RecommendationId 12345 > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/recommendations' }
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/recommendations/12345/configurations' -and $UriFilter.Count -eq 0 }
        }

        It "Accepts the recommendation id from the pipeline" {
            [PSCustomObject]@{ recommendationId = 678 } | Get-MyITProcessRecommendation > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/recommendations/678/configurations' }
        }

        It "Keeps the 1.x parameter names & the Get-Mip<_> alias" -ForEach 'Client', 'Finding', 'Initiative', 'Meeting', 'Recommendation', 'Review', 'User' {
            (Get-Alias -Name "Get-Mip$_").ResolvedCommandName | Should -Be "Get-MyITProcess$_"
            foreach ($Name in 'FilterField', 'FilterPredicate', 'FilterCondition', 'FilterOperator', 'SortField', 'SortDirection', 'Page', 'PageSize', 'AllResults') {
                (Get-Command -Name "Get-MyITProcess$_").Parameters.Keys | Should -Contain $Name
            }
        }

        It "Keeps the 1.x -OverdueReviews & -recommendationId parameters" {
            (Get-Command -Name Get-MyITProcessReview).Parameters.Keys | Should -Contain 'OverdueReviews'
            Get-MyITProcessRecommendation -recommendationId 1 > $null
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/public-api/v1/recommendations/1/configurations' }
        }

        It "Only accepts an integer recommendation id (the spec type of the path parameter)" {
            { Get-MyITProcessRecommendation -RecommendationId 'a/b c' } | Should -Throw
            Should -Invoke Invoke-MyITProcessRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $ModuleName ] write function wiring" {

        BeforeAll {
            $WriteNames     = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
            $ReadNames      = @($EndpointData.Implemented | Where-Object { -not $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)
        }

        It "Has no write functions (the MyITProcess API is read-only)" {
            $WriteNames.Count | Should -Be 0
        }

        It "Every write function asks for confirmation (SupportsShouldProcess & ConfirmImpact High)" {
            $Bad = foreach ($Name in $WriteNames) {
                $Binding = (Get-Command -Name $Name -Module $ModuleName).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
                if (-not $Binding.SupportsShouldProcess -or $Binding.ConfirmImpact -ne 'High') { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every write function uses ShouldProcess before it sends a request" {
            $Bad = foreach ($Name in $WriteNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                $Should = $Definition.IndexOf('$PSCmdlet.ShouldProcess(')
                $Send   = $Definition.IndexOf('Invoke-MyITProcessRequest @InvokeParams')
                if ($Should -lt 0 -or $Send -lt $Should) { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every read function only sends GET requests" {
            $Bad = foreach ($Name in $ReadNames) {
                $Definition = (Get-Command -Name $Name -Module $ModuleName).Definition
                if ($Definition -notmatch "Method\s*=\s*'GET'" -or $Definition -match "ShouldProcess") { $Name }
            }
            $Bad | Should -BeNullOrEmpty
        }

        It "Every alias points to an exported function" {
            $Aliases = (Get-Module -Name $ModuleName).ExportedAliases
            foreach ($Name in $Aliases.Keys) { (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Aliases[$Name].ReferencedCommand.Name }
        }

    }

}

Describe "Testing that nothing in the repository sends a write request automatically with [ $PesterTestName ]" -Tag @('public', 'writeSafety') {

    BeforeAll {

        $WriteFunctions = @($EndpointData.Implemented | Where-Object { $_.isWrite } | ForEach-Object { $_.functionName } | Select-Object -Unique)

        $RootPath   = Get-TestRootPath
        $Scripts    = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'examples') -Filter '*.ps1' -File -Recurse) + @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'tests\Live') -Filter '*.ps1' -File)

        $ModuleFiles = @(Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1' -Recurse)

    }

    It "The example scripts & the live tests do not call a write function" {
        $Scripts.Count | Should -BeGreaterThan 2
        $Calls = foreach ($Script in $Scripts) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($Script.FullName, [ref]$null, [ref]$null)
            $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ -in $WriteFunctions }
        }
        $Calls | Should -BeNullOrEmpty
    }

    It "Only the request & test functions call the web cmdlets" {
        $Callers = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Calls = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -in 'Invoke-WebRequest', 'Invoke-RestMethod', 'Invoke-Expression', 'iex' }, $true)
            if ($Calls) { $File.Name }
        }

        if ($BuildTarget -eq 'built') { $Callers | Should -Be "$ModuleName.psm1" }
        else { $Callers | Sort-Object | Should -Be @('Invoke-MyITProcessRequest.ps1', 'Test-MyITProcessAPIKey.ps1') }
    }

    It "The only function that sends a request that is not a GET request is Invoke-MyITProcessRequest" {
        $Hits = foreach ($File in $ModuleFiles) {
            $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
            $Hashtables = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.HashtableAst] }, $true)
            foreach ($Hashtable in $Hashtables) {
                foreach ($Pair in $Hashtable.KeyValuePairs) {
                    if ($Pair.Item1.Extent.Text.Trim('"', "'") -eq 'Method') {
                        $Value = $Pair.Item2.Extent.Text.Trim().Trim('"', "'")
                        if ($Value -notin 'GET', 'POST', 'PUT', 'PATCH', 'DELETE', '$Method') { "$($File.Name)=$Value" }
                    }
                }
            }
        }
        $Hits | Should -BeNullOrEmpty
    }

}
