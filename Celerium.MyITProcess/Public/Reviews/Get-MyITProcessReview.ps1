function Get-MyITProcessReview {
<#
    .SYNOPSIS
        Returns list of all active reviews / Returns list of categories up for review

    .DESCRIPTION
        Parameter set [ List ] - The Get-MyITProcessReview cmdlet invokes the GET method of the /public-api/v1/reviews endpoint (Returns list of all active reviews)

        Parameter set [ Overdue ] - The Get-MyITProcessReview cmdlet invokes the GET method of the /public-api/v1/reviews/categories/overdue endpoint (Returns list of categories up for review)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName'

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
        'id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName'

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

    .PARAMETER OverdueReviews
        Returns the categories that are up for review (overdue) instead of the reviews

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 100 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (page, pageSize, totalCount, & items) instead of only the items

    .EXAMPLE
        Get-MyITProcessReview

        Returns the result of the /public-api/v1/reviews endpoint

    .EXAMPLE
        Get-MyITProcessReview -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/reviews endpoint

    .EXAMPLE
        Get-MyITProcessReview -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/reviews endpoint whose name contains 'Example'

    .EXAMPLE
        Get-MyITProcessReview -SortField 'name' -SortDirection desc

        Returns the items of the /public-api/v1/reviews endpoint sorted by name in descending order

    .EXAMPLE
        Get-MyITProcessReview -AllResults

        Returns every item from the /public-api/v1/reviews endpoint by requesting every page of the results

    .EXAMPLE
        Get-MyITProcessReview -OverdueReviews

        Returns the result of the /public-api/v1/reviews/categories/overdue endpoint

    .EXAMPLE
        Get-MyITProcessReview -OverdueReviews -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/reviews/categories/overdue endpoint

    .EXAMPLE
        Get-MyITProcessReview -OverdueReviews -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/reviews/categories/overdue endpoint whose name contains 'Example'

    .EXAMPLE
        Get-MyITProcessReview -OverdueReviews -SortField 'name' -SortDirection desc

        Returns the items of the /public-api/v1/reviews/categories/overdue endpoint sorted by name in descending order

    .EXAMPLE
        Get-MyITProcessReview -OverdueReviews -AllResults

        Returns every item from the /public-api/v1/reviews/categories/overdue endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/reviews
        Endpoint : GET /public-api/v1/reviews/categories/overdue

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Reviews/Get-MyITProcessReview.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    [Alias('Get-MipReview')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateSet('id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName')]
        [string]$FilterField,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateSet('equal', 'notEqual', 'greaterThan', 'lessThan', 'contains')]
        [string]$FilterPredicate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [string]$FilterCondition,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateSet('and', 'or')]
        [string]$FilterOperator,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$QueryFilter,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateSet('id', 'name', 'status', 'assignedEngineer.id', 'assignedEngineer.fullName', 'assignedVCIO.id', 'assignedVCIO.fullName', 'createdDate', 'lastUpdatedDate', 'client.id', 'client.name', 'engineerDueDate', 'engineerCompleteDate', 'vcioDueDate', 'vcioCompleteDate', 'fullName')]
        [string]$SortField,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateSet('asc', 'desc')]
        [string]$SortDirection,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$SortingRule,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
        [ValidateRange(1, 100)]
        [int64]$PageSize,

        [Parameter(Mandatory = $true, ParameterSetName = 'Overdue')]
        [switch]$OverdueReviews,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'Overdue')]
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
            'Overdue' {
                $ResourceUri = "/public-api/v1/reviews/categories/overdue"
                $UriParameters = Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters -Exclude 'OverdueReviews'
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['pageSize'] = 100 }
            }
            default {
                $ResourceUri = "/public-api/v1/reviews"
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
