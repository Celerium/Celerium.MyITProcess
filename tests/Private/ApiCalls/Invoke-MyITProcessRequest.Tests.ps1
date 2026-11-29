<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-MyITProcessRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-MyITProcessRequest function

.DESCRIPTION
    Pester tests for the Invoke-MyITProcessRequest function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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
    Add-FakeHttpException

    Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
    Add-MyITProcessAPIKey -ApiKey 'secret-key'

    $ExpectedAuthorization = 'secret-key'

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/json; charset=utf-8', [byte[]]$Bytes)
        if (-not $Bytes) { $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Content) }
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new($Bytes)
        }
    }

    function New-PagedResponse {
        # Creates a paged response such as the /public-api/v1/clients endpoint returns
        param ([int]$Page, [int]$TotalPages)
        $Body = [ordered]@{
            page        = $Page
            pageSize    = 2
            totalCount  = $TotalPages * 2
            items       = @( @{ id = "$Page-a" }, @{ id = "$Page-b" } )
        }
        New-FakeResponse -Content ($Body | ConvertTo-Json -Depth 5 -Compress)
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] write requests" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"agentUuid":"1"}' }
        }

        It "Exposes every method" {
            $Attribute = (Get-Command Invoke-MyITProcessRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET', 'POST', 'PUT', 'PATCH', 'DELETE')
        }

        It "Sends the [ <_> ] method with the body & query string" -ForEach 'POST', 'PUT', 'PATCH', 'DELETE' {
            Invoke-MyITProcessRequest -Method $_ -ResourceURI '/v1/dtc/agent/1/bandwidth' -UriFilter @{ clientId = 5 } -Data @{ a = 1 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $_ -and "$Uri" -eq 'https://api.example.org/v1/dtc/agent/1/bandwidth?clientId=5' -and $Body -eq '{"a":1}' -and $ContentType -like 'application/json*'
            }
        }

        It "Sends a JSON string body as is" {
            Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -Data '{"x":[1,2]}' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body -eq '{"x":[1,2]}' }
        }

        It "Never retries a write request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -WarningAction SilentlyContinue } | Should -Throw '*503*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Ignores -AllResults for a write request" {
            Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -AllResults > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"serialNumber":"ABC"}' }
        }

        AfterEach {
            Add-MyITProcessBaseURI -BaseURI 'https://api.example.org'
            Add-MyITProcessAPIKey -ApiKey 'secret-key'
        }

        It "Throws when the base uri or API key is not set" {
            Remove-MyITProcessAPIKey
            { Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' } | Should -Throw '*Add-MyITProcessAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with the MITP-API-KEY header, the user agent, & the query string" {
            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -UriFilter @{ page = 2; pageSize = 10 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq 'https://api.example.org/public-api/v1/clients?page=2&pageSize=10' -and
                $Headers['MITP-API-KEY'] -eq $ExpectedAuthorization -and $Headers['Accept'] -eq 'application/json' -and $UserAgent -match '^Celerium.MyITProcess/'
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-MyITProcessRequest -ResourceURI 'public-api/v1/clients' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/public-api/v1/clients' }
        }

        It "Sends additional headers but never overwrites the MITP-API-KEY header" {
            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -Headers @{ 'X-Test' = '1'; 'MITP-API-KEY' = 'other' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['X-Test'] -eq '1' -and $Headers['MITP-API-KEY'] -eq $ExpectedAuthorization
            }
        }

        It "Sends the data parameter as a JSON body" {
            Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth' -Data @{ pauseWhileMetered = $true } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body -eq '{"pauseWhileMetered":true}' }
        }

        It "Does not store the API key in the debug variable" {
            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' > $null
            $DebugValue = Get-Variable -Name 'Invoke_MyITProcessRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Headers['MITP-API-KEY'] | Should -Be '*******'
            ($DebugValue.Headers.Values -join ' ') | Should -Not -Match ([regex]::Escape($ExpectedAuthorization))
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns the items of a paged response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 }
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients'
            @($Result).Count | Should -Be 2
            $Result[0].id | Should -Be '1-a'
        }


        It "Returns the full response with -Raw" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-PagedResponse -Page 1 -TotalPages 3 }
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -Raw
            $Result.totalCount | Should -Be 6
            $Result.pageSize | Should -Be 2
            @($Result.items).Count | Should -Be 2
        }

        It "Returns the items of a response that only has an items property" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"items":[{"poolName":"a"},{"poolName":"b"}]}' }
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/other').poolName | Should -Be @('a', 'b')
        }

        It "Returns an object response as is" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"serialNumber":"ABC","name":"Device"}' }
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC'
            $Result.serialNumber | Should -Be 'ABC'
            $Result.name | Should -Be 'Device'
        }

        It "Returns the items of an array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"saasCustomerId":1},{"saasCustomerId":2}]' }
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/other').saasCustomerId | Should -Be @(1, 2)
        }

        It "Returns an array response with one item" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"saasCustomerId":1}]' }
            $Result = @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/other')
            $Result.Count | Should -Be 1
            $Result[0].saasCustomerId | Should -Be 1
        }

        It "Returns nothing for an empty array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[]' }
            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/other' | Should -BeNullOrEmpty
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            $Result = Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/1/bandwidth'
            $Result | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It "Returns text responses as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            Invoke-MyITProcessRequest -ResourceURI '/v1/example' | Should -Be 'OK'
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"name":"Caf' + [char]0x00E9 + '"}') -ContentType 'application/json' }
            (Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC').name | Should -Be ('Caf' + [char]0x00E9)
        }

        It "Returns binary data as a byte array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Bytes ([byte[]](137, 80, 78, 71)) -ContentType 'image/png' }
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC/asset/C/screenshot/latest'
            $Result.GetType().Name | Should -Be 'Byte[]'
            $Result.Count | Should -Be 4
        }

        It "Saves the response to a file with -OutFile" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Bytes ([byte[]](137, 80, 78, 71)) -ContentType 'image/png' }
            $OutFile = Join-Path -Path $TestDrive -ChildPath 'screenshot.png'

            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC/asset/C/screenshot/latest' -OutFile $OutFile

            $Result.FullName | Should -Be (Get-Item -LiteralPath $OutFile).FullName
            [System.IO.File]::ReadAllBytes($OutFile) | Should -Be ([byte[]](137, 80, 78, 71))
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Headers['Accept'] -eq '*/*' }
        }

    }

    Context "[ $CommandName ] paging" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Page = if ("$Uri" -match '[?&]page=(\d+)') { [int]$Matches[1] } else { 1 }
                New-PagedResponse -Page $Page -TotalPages 3
            }
        }

        It "Returns only the first page by default" {
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients').Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Requests every page with -AllResults" {
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -UriFilter @{ pageSize = 2 } -AllResults

            @($Result).Count | Should -Be 6
            $Result.id | Should -Be @('1-a', '1-b', '2-a', '2-b', '3-a', '3-b')
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            foreach ($Page in 1..3) {
                Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq "https://api.example.org/public-api/v1/clients?page=$Page&pageSize=2" }
            }
        }

        It "Starts at the page query parameter" {
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -UriFilter @{ page = 2; pageSize = 2 } -AllResults).Count | Should -Be 4
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Returns every item & the paging properties with -AllResults -Raw" {
            $Result = Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -UriFilter @{ pageSize = 2 } -AllResults -Raw
            @($Result.items).Count | Should -Be 6
            $Result.page | Should -Be 1
            $Result.pageSize | Should -Be 6
            $Result.totalCount | Should -Be 6
        }

        It "Requests 100 items (the maximum) with each page when -AllResults is used without a page size" {
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -AllResults).Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/public-api/v1/clients?page=1&pageSize=100' }
        }


        It "Stops when the response does not have paging properties" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"id":1},{"id":2}]' }
            @(Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/other' -AllResults).Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops when there are no pages" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"page":1,"pageSize":100,"totalCount":0,"items":[]}' }
            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -AllResults | Should -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 401; Message = '*401*Unauthorized*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*not found*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                throw $Ex
            }
            { Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('unavailable')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                    throw $Ex
                }
                New-FakeResponse -Content '{"serialNumber":"ABC"}'
            }

            (Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC' -WarningAction SilentlyContinue).serialNumber | Should -Be 'ABC'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('rate limited')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = 429; Headers = @{ 'Retry-After' = '7' } }
                    throw $Ex
                }
                New-FakeResponse -Content '{"serialNumber":"ABC"}'
            }

            Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients/ABC' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Uses the API error detail in the exception message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Bad Request')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 400; Headers = @{} }
                $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'BadRequest', 'InvalidOperation', $null)
                $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"message":"The since value is not valid"}')
                throw $Record
            }
            { Invoke-MyITProcessRequest -ResourceURI '/v1/report/activity-log' -WarningAction SilentlyContinue } | Should -Throw '*The since value is not valid*'
        }

    }

}
