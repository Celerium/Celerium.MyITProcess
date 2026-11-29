---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c126d9ca-1e95-4e43-8000-078d76c81f29
Module Name: Celerium.MyITProcess
PlatyPS schema version: 2024-05-01
title: Celerium.MyITProcess Module
parent: Home
---

# Celerium.MyITProcess Module

## Description

This module provides a PowerShell wrapper for the MyITProcess (Kaseya) public reporting REST API (v1). MyITProcess offers MSPs a seamless process for developing IT standards, increasing alignment across client platforms, & providing proactive solutions for clients. Every endpoint of the read-only API has a Get-MyITProcess* function that supports filtering, sorting, & paging

## Celerium.MyITProcess

### [Add-MyITProcessAPIKey](site/Internal/Add-MyITProcessAPIKey.md)

Sets the API key used to authenticate all API calls

### [Add-MyITProcessBaseURI](site/Internal/Add-MyITProcessBaseURI.md)

Sets the base URI for the MyITProcess API connection

### [ConvertTo-MyITProcessQueryString](site/Internal/ConvertTo-MyITProcessQueryString.md)

Converts uri filter parameters into a query string

### [Export-MyITProcessModuleSettings](site/Internal/Export-MyITProcessModuleSettings.md)

Exports the MyITProcess BaseURI, API, & JSON configuration information to file

### [Get-MyITProcessAPIKey](site/Internal/Get-MyITProcessAPIKey.md)

Gets the MyITProcess API key

### [Get-MyITProcessBaseURI](site/Internal/Get-MyITProcessBaseURI.md)

Shows the MyITProcess base URI

### [Get-MyITProcessClient](site/Clients/Get-MyITProcessClient.md)

Returns list of all clients (both active and inactive)

### [Get-MyITProcessFinding](site/Findings/Get-MyITProcessFinding.md)

Returns list of all findings

### [Get-MyITProcessInitiative](site/Initiatives/Get-MyITProcessInitiative.md)

Returns list of all initiatives

### [Get-MyITProcessMeeting](site/Meetings/Get-MyITProcessMeeting.md)

Returns list of all meetings

### [Get-MyITProcessModuleSettings](site/Internal/Get-MyITProcessModuleSettings.md)

Gets the saved MyITProcess configuration settings

### [Get-MyITProcessRecommendation](site/Recommendations/Get-MyITProcessRecommendation.md)

Returns list of all recommendations / Returns list of recommendation's configurations

### [Get-MyITProcessReview](site/Reviews/Get-MyITProcessReview.md)

Returns list of all active reviews / Returns list of categories up for review

### [Get-MyITProcessUriParameter](site/Internal/Get-MyITProcessUriParameter.md)

Gets the query string parameters from a public function

### [Get-MyITProcessUser](site/Users/Get-MyITProcessUser.md)

Returns list of all active users

### [Import-MyITProcessModuleSettings](site/Internal/Import-MyITProcessModuleSettings.md)

Imports the MyITProcess BaseURI, API, & JSON configuration information to the current session

### [Invoke-MyITProcessRequest](site/Internal/Invoke-MyITProcessRequest.md)

Makes an API request to the MyITProcess API

### [Remove-MyITProcessAPIKey](site/Internal/Remove-MyITProcessAPIKey.md)

Removes the API key from the global variable

### [Remove-MyITProcessBaseURI](site/Internal/Remove-MyITProcessBaseURI.md)

Removes the MyITProcess base URI global variable

### [Remove-MyITProcessModuleSettings](site/Internal/Remove-MyITProcessModuleSettings.md)

Removes the stored MyITProcess configuration folder

### [Test-MyITProcessAPIKey](site/Internal/Test-MyITProcessAPIKey.md)

Test the MyITProcess API key
