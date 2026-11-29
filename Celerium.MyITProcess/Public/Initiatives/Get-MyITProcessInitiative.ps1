function Get-MyITProcessInitiative {
<#
    .SYNOPSIS
        Returns list of all initiatives

    .DESCRIPTION
        The Get-MyITProcessInitiative cmdlet invokes the GET method of the /public-api/v1/initiatives endpoint (Returns list of all initiatives)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'client.id', 'client.name', 'title', 'description', 'isArchived'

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
        'id', 'client.id', 'client.name', 'title', 'description', 'isArchived'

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

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 100 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (page, pageSize, totalCount, & items) instead of only the items

    .EXAMPLE
        Get-MyITProcessInitiative

        Returns the result of the /public-api/v1/initiatives endpoint

    .EXAMPLE
        Get-MyITProcessInitiative -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/initiatives endpoint

    .EXAMPLE
        Get-MyITProcessInitiative -FilterField 'id' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/initiatives endpoint whose id contains 'Example'

    .EXAMPLE
        Get-MyITProcessInitiative -SortField 'id' -SortDirection desc

        Returns the items of the /public-api/v1/initiatives endpoint sorted by id in descending order

    .EXAMPLE
        Get-MyITProcessInitiative -AllResults

        Returns every item from the /public-api/v1/initiatives endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/initiatives

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Initiatives/Get-MyITProcessInitiative.html
#>

    [CmdletBinding()]
    [Alias('Get-MipInitiative')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'client.id', 'client.name', 'title', 'description', 'isArchived')]
        [string]$FilterField,

        [Parameter(Mandatory = $false)]
        [ValidateSet('equal', 'notEqual', 'greaterThan', 'lessThan', 'contains')]
        [string]$FilterPredicate,

        [Parameter(Mandatory = $false)]
        [string]$FilterCondition,

        [Parameter(Mandatory = $false)]
        [ValidateSet('and', 'or')]
        [string]$FilterOperator,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$QueryFilter,

        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'client.id', 'client.name', 'title', 'description', 'isArchived')]
        [string]$SortField,

        [Parameter(Mandatory = $false)]
        [ValidateSet('asc', 'desc')]
        [string]$SortDirection,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [hashtable[]]$SortingRule,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false)]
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

        $ResourceUri = "/public-api/v1/initiatives"
        $UriParameters = Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['pageSize'] = 100 }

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
