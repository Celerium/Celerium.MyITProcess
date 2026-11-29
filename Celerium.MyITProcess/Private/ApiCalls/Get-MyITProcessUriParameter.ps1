function Get-MyITProcessUriParameter {
<#
    .SYNOPSIS
        Gets the query string parameters from a public function

    .DESCRIPTION
        The Get-MyITProcessUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as query string parameters

        PowerShell common parameters, module parameters (AllResults, Raw, & OutFile), and any
        parameter used elsewhere in the request (path, header, & body parameters) are removed

        The filter & sort parameters are converted to the query objects that the MyITProcess API expects
            FilterField, FilterPredicate, FilterCondition, FilterOperator, & QueryFilter = queryFilters
            SortField, SortDirection, & SortingRule                                   = sortingRules

        A sorting rule without a direction is sent with the asc direction because MyITProcess requires it

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Exclude
        Names of parameters that are not query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to the API parameter name

        Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (PageSize = pageSize)

    .EXAMPLE
        Get-MyITProcessUriParameter -BoundParameter $PSBoundParameters -Exclude 'RecommendationId'

        Returns a hashtable of all bound parameters except common parameters & RecommendationId

    .EXAMPLE
        Get-MyITProcessUriParameter -BoundParameter @{ FilterField = 'name'; FilterPredicate = 'contains'; FilterCondition = 'Celerium' }

        Returns @{ queryFilters = @( [ordered]@{ field = 'name'; predicate = 'contains'; condition = 'Celerium' } ) }

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'AllResults', 'Raw', 'OutFile'
        ) + $Exclude

        $FilterParameters   = @('FilterField', 'FilterPredicate', 'FilterCondition', 'FilterOperator', 'QueryFilter')
        $SortParameters     = @('SortField', 'SortDirection', 'SortingRule')

        function ConvertTo-QueryObject {
            # Keeps the known keys of a user defined hashtable in the order the API documents them
            param ([System.Collections.IDictionary]$Hashtable, [string[]]$KeyOrder)

            $Result = [ordered]@{}
            foreach ($Key in $KeyOrder) {
                foreach ($Name in $Hashtable.Keys) { if ($Name -eq $Key -and $null -ne $Hashtable[$Name]) { $Result[$Key] = $Hashtable[$Name] } }
            }
            foreach ($Name in $Hashtable.Keys) {
                if ($KeyOrder -notcontains $Name -and $null -ne $Hashtable[$Name]) { $Result[$Name] = $Hashtable[$Name] }
            }

            return $Result
        }

    }

    process {

        $UriFilter = @{}

        foreach ($Key in $BoundParameter.Keys) {

            if ($ExcludedParameters -contains $Key -or $FilterParameters -contains $Key -or $SortParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] } else { $Key.Substring(0,1).ToLowerInvariant() + $Key.Substring(1) }
            $UriFilter[$ApiName] = $BoundParameter[$Key]

        }

        # MyITProcess ignores pageSize when page is not defined
        if ($UriFilter.ContainsKey('pageSize') -and -not $UriFilter.ContainsKey('page')) { $UriFilter['page'] = 1 }

        #Region     [ queryFilters ]

        $QueryFilters = [System.Collections.Generic.List[object]]::new()

        if ($BoundParameter.ContainsKey('FilterField')) {

            $QueryFilter = [ordered]@{
                field       = $BoundParameter['FilterField']
                predicate   = if ($BoundParameter['FilterPredicate']) { $BoundParameter['FilterPredicate'] } else { 'equal' }
            }
            if ($BoundParameter.ContainsKey('FilterCondition') -and $null -ne $BoundParameter['FilterCondition']) { $QueryFilter['condition'] = "$($BoundParameter['FilterCondition'])" }
            if ($BoundParameter['FilterOperator']) { $QueryFilter['operator'] = $BoundParameter['FilterOperator'] }

            $QueryFilters.Add($QueryFilter)

        }
        elseif ($BoundParameter.ContainsKey('FilterPredicate') -or $BoundParameter.ContainsKey('FilterCondition') -or $BoundParameter.ContainsKey('FilterOperator')) {
            throw 'The -FilterPredicate, -FilterCondition, & -FilterOperator parameters require the -FilterField parameter'
        }

        foreach ($Filter in @($BoundParameter['QueryFilter'] | Where-Object { $null -ne $_ })) {
            if (-not $Filter['field']) { throw 'Every -QueryFilter hashtable requires a field key' }
            $QueryFilters.Add( (ConvertTo-QueryObject -Hashtable $Filter -KeyOrder 'field', 'predicate', 'condition', 'operator') )
        }

        if ($QueryFilters.Count) { $UriFilter['queryFilters'] = $QueryFilters.ToArray() }

        #EndRegion  [ queryFilters ]

        #Region     [ sortingRules ]

        $SortingRules = [System.Collections.Generic.List[object]]::new()

        if ($BoundParameter.ContainsKey('SortField')) {

            # MyITProcess requires the direction of a sorting rule
            $SortingRule = [ordered]@{
                field       = $BoundParameter['SortField']
                direction   = if ($BoundParameter['SortDirection']) { $BoundParameter['SortDirection'] } else { 'asc' }
            }

            $SortingRules.Add($SortingRule)

        }
        elseif ($BoundParameter.ContainsKey('SortDirection')) {
            throw 'The -SortDirection parameter requires the -SortField parameter'
        }

        foreach ($Rule in @($BoundParameter['SortingRule'] | Where-Object { $null -ne $_ })) {
            if (-not $Rule['field']) { throw 'Every -SortingRule hashtable requires a field key' }
            $SortingRule = ConvertTo-QueryObject -Hashtable $Rule -KeyOrder 'field', 'direction'
            if (-not $SortingRule.Contains('direction')) { $SortingRule.Insert(1, 'direction', 'asc') }
            $SortingRules.Add($SortingRule)
        }

        if ($SortingRules.Count) { $UriFilter['sortingRules'] = $SortingRules.ToArray() }

        #EndRegion  [ sortingRules ]

        return $UriFilter

    }

    end {}

}
