function Get-MyITProcessRecommendation {
<#
    .SYNOPSIS
        Returns list of all recommendations / Returns list of recommendation's configurations

    .DESCRIPTION
        Parameter set [ List ] - The Get-MyITProcessRecommendation cmdlet invokes the GET method of the /public-api/v1/recommendations endpoint (Returns list of all recommendations)

        Parameter set [ Configuration ] - The Get-MyITProcessRecommendation cmdlet invokes the GET method of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint (Returns list of recommendation's configurations)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate'

    .PARAMETER FilterPredicate
        The predicate (operator) used to compare the field with the condition

        The available predicates depend on the type of the field

        Default value: equal

        Allowed values:
        'equal', 'notEqual', 'greaterThan', 'lessThan', 'contains'

    .PARAMETER FilterCondition
        The value to compare the field with

    .PARAMETER FilterOperator
        How the filter is combined with the filters defined by -QueryFilter

        Default value: and

        Allowed values:
        'and', 'or'

    .PARAMETER QueryFilter
        One or more query filters, each filter is a hashtable with the field, predicate, condition, & operator keys

        Use this parameter to filter by more than one field, such as
        @{ field = 'name'; predicate = 'contains'; condition = 'Celerium' }, @{ field = 'isActive'; predicate = 'equal'; condition = 'true'; operator = 'and' }

    .PARAMETER SortField
        Sort by a field of the returned items

        Use 'field.fieldProperty' to sort by a property of a nested object, such as client.name

        Allowed values:
        'id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate'

    .PARAMETER SortDirection
        The direction to sort the field in

        Default value: asc

        Allowed values:
        'asc', 'desc'

    .PARAMETER SortingRule
        One or more sorting rules, each rule is a hashtable with the field & direction keys

        Use this parameter to sort by more than one field, such as
        @{ field = 'name'; direction = 'asc' }, @{ field = 'createdDate'; direction = 'desc' }

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PageSize
        Defines the number of items to return with each page

        Default value: 100
        Maximum value: 100

    .PARAMETER RecommendationId
        Id of the recommendation

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 100 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (page, pageSize, totalCount, & items) instead of only the items

    .EXAMPLE
        Get-MyITProcessRecommendation

        Returns the result of the /public-api/v1/recommendations endpoint

    .EXAMPLE
        Get-MyITProcessRecommendation -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/recommendations endpoint

    .EXAMPLE
        Get-MyITProcessRecommendation -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/recommendations endpoint whose name contains 'Example'

    .EXAMPLE
        Get-MyITProcessRecommendation -SortField 'name' -SortDirection desc

        Returns the items of the /public-api/v1/recommendations endpoint sorted by name in descending order

    .EXAMPLE
        Get-MyITProcessRecommendation -AllResults

        Returns every item from the /public-api/v1/recommendations endpoint by requesting every page of the results

    .EXAMPLE
        Get-MyITProcessRecommendation -RecommendationId 12345

        Returns the result of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint

    .EXAMPLE
        Get-MyITProcessRecommendation -RecommendationId 12345 -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/recommendations/{recommendationId}/configurations endpoint

    .EXAMPLE
        Get-MyITProcessRecommendation -RecommendationId 12345 -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint whose name contains 'Example'

    .EXAMPLE
        Get-MyITProcessRecommendation -RecommendationId 12345 -SortField 'name' -SortDirection desc

        Returns the items of the /public-api/v1/recommendations/{recommendationId}/configurations endpoint sorted by name in descending order

    .EXAMPLE
        Get-MyITProcessRecommendation -RecommendationId 12345 -AllResults

        Returns every item from the /public-api/v1/recommendations/{recommendationId}/configurations endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/recommendations
        Endpoint : GET /public-api/v1/recommendations/{recommendationId}/configurations

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Recommendations/Get-MyITProcessRecommendation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    [Alias('Get-MipRecommendation')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Configuration')]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$RecommendationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateSet('id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate')]
        [string]$FilterField,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateSet('equal', 'notEqual', 'greaterThan', 'lessThan', 'contains')]
        [string]$FilterPredicate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [string]$FilterCondition,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateSet('and', 'or')]
        [string]$FilterOperator,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$QueryFilter,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateSet('id', 'parentId', 'client.id', 'client.name', 'initiative.id', 'name', 'description', 'budget', 'budgetMonth', 'hours', 'type', 'responsibleParty', 'status', 'priority', 'isArchived', 'location', 'expirationDate')]
        [string]$SortField,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateSet('asc', 'desc')]
        [string]$SortDirection,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$SortingRule,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [ValidateRange(1, 100)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Configuration')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'Configuration' {
                $ResourceUri = "/public-api/v1/recommendations/$([System.Uri]::EscapeDataString($RecommendationId))/configurations"
                $UriParameters = Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters -Exclude 'RecommendationId'
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['pageSize'] = 100 }
            }
            default {
                $ResourceUri = "/public-api/v1/recommendations"
                $UriParameters = Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['pageSize'] = 100 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-MyITProcessRequest @InvokeParams

    }

    end {}

}
