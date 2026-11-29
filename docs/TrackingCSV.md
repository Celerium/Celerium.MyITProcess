---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.MyITProcess/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-MyITProcessQueryString|N/A|Yes||
|Internal||GET|Get-MyITProcessUriParameter|N/A|Yes||
|Internal||GET|Invoke-MyITProcessRequest|N/A|Yes||
|Internal||PUT|Add-MyITProcessAPIKey|N/A|Yes||
|Internal||GET|Get-MyITProcessAPIKey|N/A|Yes||
|Internal||DELETE|Remove-MyITProcessAPIKey|N/A|Yes||
|Internal||GET|Test-MyITProcessAPIKey|N/A|Yes||
|Internal||PUT|Add-MyITProcessBaseURI|N/A|Yes||
|Internal||GET|Get-MyITProcessBaseURI|N/A|Yes||
|Internal||DELETE|Remove-MyITProcessBaseURI|N/A|Yes||
|Internal||PUT|Export-MyITProcessModuleSettings|N/A|Yes||
|Internal||GET|Get-MyITProcessModuleSettings|N/A|Yes||
|Internal||GET|Import-MyITProcessModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-MyITProcessModuleSettings|N/A|Yes||
|Clients|/public-api/v1/clients|GET|Get-MyITProcessClient|Get-MyITProcessClientsReport|Yes||
|Findings|/public-api/v1/findings|GET|Get-MyITProcessFinding||Yes||
|Initiatives|/public-api/v1/initiatives|GET|Get-MyITProcessInitiative||Yes||
|Meetings|/public-api/v1/meetings|GET|Get-MyITProcessMeeting||Yes||
|Recommendations|/public-api/v1/recommendations/{recommendationId}/configurations|GET|Get-MyITProcessRecommendation|Invoke-ClientOverviewExample|Yes|Parameter set Configuration|
|Recommendations|/public-api/v1/recommendations|GET|Get-MyITProcessRecommendation|Invoke-ClientOverviewExample|Yes|Parameter set List|
|Reviews|/public-api/v1/reviews/categories/overdue|GET|Get-MyITProcessReview|Get-MyITProcessReviewsReport|Yes|Parameter set Overdue|
|Reviews|/public-api/v1/reviews|GET|Get-MyITProcessReview|Get-MyITProcessReviewsReport|Yes|Parameter set List|
|Users|/public-api/v1/users|GET|Get-MyITProcessUser|Get-MyITProcessUsersReport|Yes||
