<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ClientOverviewExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Creates an overview of every active MyITProcess client & its open recommendations

.DESCRIPTION
    The Invoke-ClientOverviewExample script creates an overview of every active MyITProcess client,
    its alignment score, the date of its last review, & the number & budget of its recommendations

    The clients are requested with a query filter (isActive equal true) & the recommendations are
    requested once for every client with a query filter on client.id

    Every request is a read-only GET request. MyITProcess allows 50 requests per minute, so use
    -ClientName to limit the number of clients in large accounts

    The base URI & API key can be defined with the parameters, the Add-MyITProcessBaseURI &
    Add-MyITProcessAPIKey cmdlets, a saved configuration (Export-MyITProcessModuleSettings), or the
    MYITPROCESS_BASE_URI & MYITPROCESS_API_KEY environment variables

.PARAMETER BaseUri
    The base URI of the MyITProcess API

    By default the base URI that is already defined is used, otherwise https://reporting.live.myitprocess.com

.PARAMETER ApiKey
    The MyITProcess API key as a SecureString

.PARAMETER ClientName
    Only includes the clients whose name contains the defined value

.PARAMETER Path
    Saves the overview to the defined CSV file

.EXAMPLE
    .\Invoke-ClientOverviewExample.ps1

    Returns an overview of every active client using the base URI & API key that are already defined

.EXAMPLE
    .\Invoke-ClientOverviewExample.ps1 -ApiKey (Read-Host -AsSecureString) -ClientName 'Celerium' -Path .\ClientOverview.csv -Verbose

    Returns an overview of the active clients whose name contains Celerium & saves it to a CSV file

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://github.com/Celerium/Celerium.MyITProcess

#>

#Requires -Version 5.1
<# #Requires -Modules @{ ModuleName='Celerium.MyITProcess'; ModuleVersion='2.0.0' } #>

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$BaseUri,

        [Parameter()]
        [securestring]$ApiKey,

        [Parameter()]
        [string]$ClientName,

        [Parameter()]
        [string]$Path
    )

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

    if (-not (Get-Module -Name Celerium.MyITProcess | Where-Object { $_.Version -ge [version]'2.0.0' })) {
        Import-Module -Name Celerium.MyITProcess -MinimumVersion 2.0.0 -ErrorAction Stop
    }

    if ($BaseUri)   { Add-MyITProcessBaseURI -BaseURI $BaseUri }
    if ($ApiKey)    { Add-MyITProcessAPIKey -ApiKeySecureString $ApiKey }

    if (-not (Get-MyITProcessBaseURI -WarningAction SilentlyContinue)) { Add-MyITProcessBaseURI }
    if (-not (Get-MyITProcessAPIKey -WarningAction SilentlyContinue)) {
        throw 'The MyITProcess API key is not defined, use -ApiKey, Add-MyITProcessAPIKey, or the MYITPROCESS_API_KEY environment variable'
    }

#EndRegion  [ Prerequisites ]

#Region     [ Overview ]

    $Filters = @( @{ field = 'isActive'; predicate = 'equal'; condition = 'true' } )
    if ($ClientName) { $Filters += @{ field = 'name'; predicate = 'contains'; condition = $ClientName; operator = 'and' } }

    $Clients = @(Get-MyITProcessClient -QueryFilter $Filters -SortField name -AllResults)
    Write-Verbose "Found [ $($Clients.Count) ] active clients"

    $Overview = foreach ($Client in $Clients) {

        $Recommendations = @(Get-MyITProcessRecommendation -FilterField 'client.id' -FilterPredicate equal -FilterCondition $Client.id -AllResults)
        $Open            = @($Recommendations | Where-Object { -not $_.isArchived -and $_.status -notmatch '(?i)complete|declined' })

        [PSCustomObject]@{
            Client                  = $Client.name
            AlignmentScore          = $Client.alignmentScore
            LastReviewDate          = $Client.lastReviewDate
            Recommendations         = $Recommendations.Count
            OpenRecommendations     = $Open.Count
            OpenBudget              = ($Open | Measure-Object -Property budget -Sum).Sum
        }

    }

#EndRegion  [ Overview ]

#Region     [ Output ]

    if ($Path) {
        $Overview | Export-Csv -Path $Path -NoTypeInformation
        Write-Verbose "Saved the overview to [ $Path ]"
    }

    $Overview

#EndRegion  [ Output ]
