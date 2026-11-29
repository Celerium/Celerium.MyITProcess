#Region '.\Private\ApiCalls\ConvertTo-MyITProcessQueryString.ps1' -1

function ConvertTo-MyITProcessQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-MyITProcessQueryString cmdlet converts & formats a hashtable
        of parameters into a url encoded query string that is later appended to
        the resource uri of an API call

        This is an internal helper function that is used by Invoke-MyITProcessRequest

        Conversion rules:
            - $null values are skipped
            - Arrays are sent as comma separated lists
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
            - Booleans are sent as lowercase true\false
            - Hashtables & objects are sent as compressed JSON
            - Arrays of hashtables or objects are sent as repeated key\value pairs with
              one compressed JSON object each (used by queryFilters & sortingRules)

    .PARAMETER UriFilter
        Hashtable of query string parameters

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .EXAMPLE
        ConvertTo-MyITProcessQueryString -UriFilter @{ page = 1; pageSize = 10 }

        Returns 'page=1&pageSize=10'

    .EXAMPLE
        ConvertTo-MyITProcessQueryString -UriFilter @{ sortingRules = @( [ordered]@{ field = 'name'; direction = 'desc' } ) }

        Returns 'sortingRules=%7B%22field%22%3A%22name%22%2C%22direction%22%3A%22desc%22%7D'

    .EXAMPLE
        ConvertTo-MyITProcessQueryString -UriFilter @{ states = 'active','expired' } -MultiValueParameter 'states'

        Returns 'states=active&states=expired'

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/ConvertTo-MyITProcessQueryString.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$UriFilter,

        [Parameter(Mandatory = $false)]
        [string[]]$MultiValueParameter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }

            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            if ($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
                return (ConvertTo-Json -InputObject $Value -Compress -Depth 10)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Pairs = foreach ($Key in ($UriFilter.Keys | Sort-Object)) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            $EncodedKey = [System.Uri]::EscapeDataString($Key)

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {

                $Items = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { [System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $_) ) })
                if ($Items.Count -eq 0) { continue }

                $IsObjectList = @($Value | Where-Object { $_ -is [System.Collections.IDictionary] -or $_ -is [System.Management.Automation.PSCustomObject] }).Count -gt 0

                if ($MultiValueParameter -contains $Key -or $IsObjectList) { foreach ($Item in $Items) { "$EncodedKey=$Item" } }
                else { "$EncodedKey=$($Items -join ',')" }

            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return ($Pairs -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-MyITProcessQueryString.ps1' 115
#Region '.\Private\ApiCalls\Get-MyITProcessUriParameter.ps1' -1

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
#EndRegion '.\Private\ApiCalls\Get-MyITProcessUriParameter.ps1' 172
#Region '.\Private\ApiCalls\Invoke-MyITProcessRequest.ps1' -1

function Invoke-MyITProcessRequest {
<#
    .SYNOPSIS
        Makes an API request to the MyITProcess API

    .DESCRIPTION
        The Invoke-MyITProcessRequest cmdlet invokes an API request to the MyITProcess API

        This is an internal function that is used by all public functions

        GET requests are read-only. Any request that is not a GET request is a write request.
        Write requests are never retried

        By default only the data of a response is returned, such as the items of a paged response.
        Use -Raw to return the full response (page, pageSize, totalCount, & items)

        MyITProcess allows 50 requests per minute, a rate limited (429) GET request is retried

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI defined by Add-MyITProcessBaseURI

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri

        Arrays are sent as comma separated lists, dates are converted to UTC,
        booleans are sent as lowercase true\false values, and hashtables are sent as JSON.
        An array of hashtables (such as queryFilters & sortingRules) is sent as repeated
        key\value pairs with one JSON object each

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .PARAMETER Headers
        Hashtable of additional request headers

        The MITP-API-KEY header cannot be overwritten

    .PARAMETER Data
        Optional object to send as the JSON request body

        A string is sent as is and must already be JSON, any other object is converted to JSON

    .PARAMETER AllResults
        Returns all items from an endpoint by requesting every page (page & pageSize) of the results

        When pageSize is not defined 100 items (the maximum) are requested with each page

        Ignored for write requests

    .PARAMETER Raw
        Returns the full API response object (page, pageSize, totalCount, & items) instead of only the items

    .PARAMETER OutFile
        Saves the response to the defined file instead of returning it, used by endpoints that
        return binary data such as screenshots

        The file object is returned

    .EXAMPLE
        Invoke-MyITProcessRequest -Method GET -ResourceURI '/public-api/v1/clients' -UriFilter @{ page = 1; pageSize = 10 }

        Invoke a rest method against the defined resource using the provided query parameters

    .EXAMPLE
        Invoke-MyITProcessRequest -ResourceURI '/public-api/v1/clients' -AllResults

        Returns every client by requesting every page of the results

    .EXAMPLE
        Invoke-MyITProcessRequest -Method PUT -ResourceURI '/v1/dtc/agent/12345/bandwidth' -Data @{ pauseWhileMetered = $true }

        Sends a write request with a JSON body

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Invoke-MyITProcessRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        [string[]]$MultiValueParameter,

        [Parameter()]
        [hashtable]$Headers,

        [Parameter()]
        $Data,

        [Parameter()]
        [switch]$AllResults,

        [Parameter()]
        [switch]$Raw,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OutFile
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $PageResults    = $AllResults -and -not $IsWrite

        $BaseUri = Get-MyITProcessBaseURI -WarningAction SilentlyContinue
        $ApiKey  = Get-MyITProcessAPIKey -AsPlainText -WarningAction SilentlyContinue
        if (-not $BaseUri -or -not $ApiKey) {
            throw "No authentication method or base uri found, please run Add-MyITProcessAPIKey & Add-MyITProcessBaseURI to continue"
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        # The MyITProcess API uses an API key that is sent in the MITP-API-KEY header
        $Credential = $ApiKey
        $ApiKey     = $null

        $RequestHeaders = @{}
        foreach ($Key in $Headers.Keys) { $RequestHeaders[$Key] = $Headers[$Key] }
        $RequestHeaders['MITP-API-KEY']     = $Credential
        $RequestHeaders['Accept']           = if ($OutFile) { '*/*' } else { 'application/json' }

        $ResourceURI = '/' + $ResourceURI.TrimStart('/')

        function Get-ResponseDataName {
            # Paged responses return the data in the items property next to the page, pageSize, & totalCount properties
            param ($Response)

            if ($Response -isnot [System.Management.Automation.PSCustomObject]) { return $null }

            $Names = @($Response.PSObject.Properties.Name)
            if ($Names -contains 'items') { return 'items' }

            return $null
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $AllResponseData    = [System.Collections.Generic.List[object]]::new()
        $LastResponse       = $null
        $DataName           = $null
        $MorePages          = $false

        $Filter = @{}
        foreach ($Key in $UriFilter.Keys) { $Filter[$Key] = $UriFilter[$Key] }

        $Page = if ($Filter['page']) { [int]$Filter['page'] } else { 1 }
        if ($PageResults -and -not $Filter['pageSize']) { $Filter['pageSize'] = 100 }

        do {

            if ($PageResults) { $Filter['page'] = $Page }

            $QueryString    = ConvertTo-MyITProcessQueryString -UriFilter $Filter -MultiValueParameter $MultiValueParameter
            $TargetUri      = $BaseUri + $ResourceURI
            if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

            $InvokeParams = @{
                Method          = $Method
                Uri             = $TargetUri
                Headers         = $RequestHeaders
                UserAgent       = $MyITProcessModuleUserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Data')) {
                $InvokeParams.Body          = if ($Data -is [string]) { $Data } else { ConvertTo-Json -InputObject $Data -Depth $MyITProcessModuleJSONConversionDepth -Compress }
                $InvokeParams.ContentType   = 'application/json; charset=utf-8'
            }

            # Keeps the API keys out of the debug variable
            $DebugParams = @{} + $InvokeParams
            $DebugParams.Headers = @{} + $RequestHeaders
            $DebugParams.Headers['MITP-API-KEY'] = '*******'
            Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false

            $RetryCount = 0
            $RetryMax   = 3
            $Response   = $null

            while ($null -eq $Response) {

                try {
                    $WebResponse    = Invoke-WebRequest @InvokeParams
                    $Bytes          = $WebResponse.RawContentStream.ToArray()
                    $ContentType    = "$($WebResponse.Headers['Content-Type'])"

                    if ($OutFile) {
                        $Response = $Bytes
                    }
                    elseif ($ContentType -and $ContentType -notmatch 'json|text|xml') {
                        # Binary data such as a screenshot is returned as a byte array
                        $Response = $Bytes
                    }
                    else {
                        # Windows PowerShell decodes responses without a charset as ISO-8859-1
                        $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

                        if ($ContentType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') {
                            if ($Content.Trim()) { $Response = $Content | ConvertFrom-Json }

                            # An array with zero or one item is not returned as an array when it is converted from JSON
                            if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }
                        }
                        else { $Response = $Content }
                    }

                    if ($null -eq $Response -or ($Response -is [string] -and -not $Response.Trim())) { $Response = [PSCustomObject]@{} }
                }
                catch {

                    $ErrorRecord    = $_
                    $StatusCode     = $null
                    $RetryAfter     = $null

                    if ($ErrorRecord.Exception.Response) {
                        $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                        try {
                            $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                            if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                                if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                            }
                            elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                        }
                        catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                    }

                    # Prefer the error detail returned by the API
                    $Detail = $ErrorRecord.Exception.Message
                    if ($ErrorRecord.ErrorDetails.Message) {
                        try {
                            $ApiError = $ErrorRecord.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                            if ($ApiError.message)          { $Detail = "$($ApiError.message)" }
                            elseif ($ApiError.error.message){ $Detail = "$($ApiError.error.message)" }
                            elseif ($ApiError.error)        { $Detail = "$($ApiError.error)" }
                            else                            { $Detail = $ErrorRecord.ErrorDetails.Message }
                        }
                        catch { $Detail = $ErrorRecord.ErrorDetails.Message }
                    }

                    # A write request is never sent again because it could be applied twice
                    $Retryable = (-not $IsWrite) -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 ) )

                    if (-not $Retryable) {
                        Write-Warning 'The [ Invoke_MyITProcessRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                        switch ($StatusCode) {
                            401     { throw "Invoke-MyITProcessRequest : [ 401 ] Unauthorized, verify the API keys - [ $ResourceURI ]" }
                            403     { throw "Invoke-MyITProcessRequest : [ 403 ] Forbidden, the API keys are not allowed to access this resource - [ $ResourceURI ]" }
                            404     { throw "Invoke-MyITProcessRequest : [ 404 ] URI not found - [ $ResourceURI ]" }
                            default { throw "Invoke-MyITProcessRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                        }
                    }

                    $RetryCount++
                    if ($RetryCount -ge $RetryMax) {
                        throw "Invoke-MyITProcessRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                    }

                    $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                    if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                    Write-Warning "Invoke-MyITProcessRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                    Start-Sleep -Seconds $WaitTime

                }

            }

            $LastResponse   = $Response
            $MorePages      = $false
            $DataName       = Get-ResponseDataName -Response $Response

            if ($PageResults -and $DataName -and $Response.PSObject.Properties['totalCount']) {

                $PageSize   = [int]$Filter['pageSize']
                $TotalPages = [int][Math]::Ceiling( [double]$Response.totalCount / [Math]::Max($PageSize, 1) )
                Write-Verbose "[ $FunctionName ] - Processing page [ $Page ] of [ $TotalPages ]"

                foreach ($Item in @($Response.$DataName)) { if ($null -ne $Item) { $AllResponseData.Add($Item) } }

                if ($Page -lt $TotalPages) {
                    $Page++
                    $MorePages = $true
                }

            }

        } while ($MorePages)

        if ($OutFile) {
            $OutPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile)
            [System.IO.File]::WriteAllBytes($OutPath, [byte[]]$LastResponse)
            return (Get-Item -LiteralPath $OutPath)
        }

        $WasPaged = $PageResults -and $DataName -and $LastResponse.PSObject.Properties['totalCount']

        if ($WasPaged -and $Raw) {
            return [PSCustomObject]@{
                page        = 1
                pageSize    = $AllResponseData.Count
                totalCount  = $LastResponse.totalCount
                $DataName   = $AllResponseData.ToArray()
            }
        }
        if ($WasPaged)  { return $AllResponseData.ToArray() }
        if ($Raw)       { return $LastResponse }

        if ($DataName)  { return $LastResponse.$DataName }

        if ($LastResponse -is [byte[]]) { return ,$LastResponse }

        return $LastResponse

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-MyITProcessRequest.ps1' 353
#Region '.\Private\ApiKeys\Add-MyITProcessAPIKey.ps1' -1

function Add-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Sets the API key used to authenticate all API calls

    .DESCRIPTION
        The Add-MyITProcessAPIKey cmdlet sets the API key which is used to
        authenticate all API calls made to the MyITProcess API

        The API key is stored in memory as a SecureString & is sent in the
        MITP-API-KEY request header

        MyITProcess API keys are created in MyITProcess
            Account > API Keys

    .PARAMETER ApiKey
        Defines your API key as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the API key which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the API key

    .EXAMPLE
        Add-MyITProcessAPIKey

        Prompts to enter in the API key which will be stored as a SecureString

    .EXAMPLE
        Add-MyITProcessAPIKey -ApiKey '123456789'

        Converts the API key to a SecureString and stores it in a global variable

    .EXAMPLE
        '123456789' | Add-MyITProcessAPIKey

        The API key is passed in from the pipeline

    .EXAMPLE
        Add-MyITProcessAPIKey -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the API key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Add-MipApiKey', 'Set-MipApiKey', 'Set-MyITProcessAPIKey')]
    Param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'MyITProcessModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Add-MyITProcessAPIKey.ps1' 90
#Region '.\Private\ApiKeys\Get-MyITProcessAPIKey.ps1' -1

function Get-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Gets the MyITProcess API key

    .DESCRIPTION
        The Get-MyITProcessAPIKey cmdlet gets the MyITProcess API key from
        the global variable

        By default the API key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API key in plain text

    .EXAMPLE
        Get-MyITProcessAPIKey

        Gets the API key and returns it as a SecureString

    .EXAMPLE
        Get-MyITProcessAPIKey -AsPlainText

        Gets the API key and returns it as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipApiKey')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($MyITProcessModuleApiKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($MyITProcessModuleApiKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $MyITProcessModuleApiKey }

            }
            else { Write-Warning "The MyITProcess API key is not set. Run Add-MyITProcessAPIKey to set the API key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-MyITProcessAPIKey.ps1' 69
#Region '.\Private\ApiKeys\Remove-MyITProcessAPIKey.ps1' -1

function Remove-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Removes the API key from the global variable

    .DESCRIPTION
        The Remove-MyITProcessAPIKey cmdlet removes the API key
        from the global variable

    .EXAMPLE
        Remove-MyITProcessAPIKey

        Removes the API key from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipApiKey')]
    Param ()

    begin {}

    process {

        if ([bool]$MyITProcessModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('MyITProcessModuleApiKey')) {
                Remove-Variable -Name 'MyITProcessModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The MyITProcess API key is not set. Nothing to remove" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-MyITProcessAPIKey.ps1' 42
#Region '.\Private\ApiKeys\Test-MyITProcessAPIKey.ps1' -1

function Test-MyITProcessAPIKey {
<#
    .SYNOPSIS
        Test the MyITProcess API key

    .DESCRIPTION
        The Test-MyITProcessAPIKey cmdlet tests the base URI & API key that
        are defined by the Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /public-api/v1/users endpoint that
        only asks for one user

        A 200 status code means the base URI & API key are valid. A 401 status code means
        the API key was not accepted

    .PARAMETER BaseUri
        Define the base URI for the MyITProcess API connection
        using MyITProcess's URI or a custom URI

        By default the value used is the one defined by the
        Add-MyITProcessBaseURI function

    .EXAMPLE
        Test-MyITProcessAPIKey

        Tests the base URI & API key that are defined by the
        Add-MyITProcessBaseURI & Add-MyITProcessAPIKey cmdlets

    .EXAMPLE
        Test-MyITProcessAPIKey -BaseUri https://myapi.gateway.celerium.org

        Tests the defined base URI & the API key that was defined by
        the Add-MyITProcessAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/public-api/v1/users?page=1&pageSize=1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Test-MyITProcessAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    [Alias('Test-MipApiKey')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $MyITProcessModuleBaseUri
    )

    begin { $ResourceUri = '/public-api/v1/users?page=1&pageSize=1' }

    process {

        $ApiKey = Get-MyITProcessAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API key are not set. Please run the Add-MyITProcessAPIKey & Add-MyITProcessBaseURI cmdlets before running this function"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + $ResourceUri
        Write-Verbose "Testing API key against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Headers = @{
                'MITP-API-KEY'  = $ApiKey
                'Accept'        = 'application/json'
            }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $MyITProcessModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-MyITProcessAPIKey.ps1' 127
#Region '.\Private\BaseUri\Add-MyITProcessBaseURI.ps1' -1

function Add-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the MyITProcess API connection

    .DESCRIPTION
        The Add-MyITProcessBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme and host of the URL are kept, the API paths such as
        /public-api/v1/clients are added by each function. This means the base URI
        of the 1.x versions of the module (https://reporting.live.myitprocess.com/public-api/v1)
        is also accepted

    .PARAMETER BaseURI
        Sets the base URI for the MyITProcess API connection

        The URL must use https

        Default value: https://reporting.live.myitprocess.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US'

        US = https://reporting.live.myitprocess.com

    .EXAMPLE
        Add-MyITProcessBaseURI

        The base URI will use https://reporting.live.myitprocess.com

    .EXAMPLE
        Add-MyITProcessBaseURI -DataCenter US

        The base URI will use https://reporting.live.myitprocess.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-MyITProcessBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Add-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Add-MipBaseURI', 'Set-MipBaseURI', 'Set-MyITProcessBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://reporting.live.myitprocess.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://reporting.live.myitprocess.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://reporting.live.myitprocess.com"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Authority)

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'MyITProcessModuleBaseUri'          -Value $NormalizedUri                       -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'MyITProcessModuleBaseUriComplete'  -Value ($NormalizedUri + '/public-api/v1')  -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-MyITProcessBaseURI.ps1' 90
#Region '.\Private\BaseUri\Get-MyITProcessBaseURI.ps1' -1

function Get-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Shows the MyITProcess base URI

    .DESCRIPTION
        The Get-MyITProcessBaseURI cmdlet shows the MyITProcess base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the default API path (/public-api/v1)

    .EXAMPLE
        Get-MyITProcessBaseURI

        Shows the MyITProcess base URI value defined in the global variable

    .EXAMPLE
        Get-MyITProcessBaseURI -AndApiUri

        Shows the MyITProcess base URI value with the default API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipBaseURI')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$MyITProcessModuleBaseUri) {
            if ($AndApiUri) { $MyITProcessModuleBaseUriComplete }
            else { $MyITProcessModuleBaseUri }
        }
        else { Write-Warning "The MyITProcess base URI is not set. Run Add-MyITProcessBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-MyITProcessBaseURI.ps1' 52
#Region '.\Private\BaseUri\Remove-MyITProcessBaseURI.ps1' -1

function Remove-MyITProcessBaseURI {
<#
    .SYNOPSIS
        Removes the MyITProcess base URI global variable

    .DESCRIPTION
        The Remove-MyITProcessBaseURI cmdlet removes the MyITProcess base URI from
        the global variable

    .EXAMPLE
        Remove-MyITProcessBaseURI

        Removes the MyITProcess base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipBaseURI')]
    Param ()

    begin {}

    process {

        switch ([bool]$MyITProcessModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('MyITProcessModuleBaseUri')) {
                    Remove-Variable -Name "MyITProcessModuleBaseUri" -Scope Global -Force
                    Remove-Variable -Name "MyITProcessModuleBaseUriComplete" -Scope Global -Force
                }
            }
            $false  { Write-Warning "The MyITProcess base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-MyITProcessBaseURI.ps1' 47
#Region '.\Private\ModuleSettings\Export-MyITProcessModuleSettings.ps1' -1

function Export-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Exports the MyITProcess BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-MyITProcessModuleSettings cmdlet exports the MyITProcess BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the MYITPROCESS_BASE_URI
        & MYITPROCESS_API_KEY environment variables or a secret store instead

    .PARAMETER MyITProcessConfigPath
        Define the location to store the MyITProcess configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigFile
        Define the name of the MyITProcess configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-MyITProcessModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's MyITProcess configuration file located at:
            $env:USERPROFILE\Celerium.MyITProcess\config.psd1

    .EXAMPLE
        Export-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's MyITProcess configuration file located at:
            C:\Celerium.MyITProcess\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Export-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Export-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [Alias('MyITProcessConfFile')]
        [string]$MyITProcessConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the MYITPROCESS_BASE_URI & MYITPROCESS_API_KEY environment variables or a more secure & cross-platform storage method"
        }

        $MyITProcessConfig = Join-Path -Path $MyITProcessConfigPath -ChildPath $MyITProcessConfigFile

        $GlobalModuleVariables = @('MyITProcessModuleBaseUri', 'MyITProcessModuleBaseUriComplete', 'MyITProcessModuleApiKey', 'MyITProcessModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export MyITProcess Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $MyITProcessModuleApiKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $MyITProcessConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $MyITProcessConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    MyITProcessModuleBaseUri             = '$($MyITProcessModuleBaseUri -replace "'","''")'
    MyITProcessModuleBaseUriComplete     = '$($MyITProcessModuleBaseUriComplete -replace "'","''")'
    MyITProcessModuleApiKey              = '$SecureString'
    MyITProcessModuleJSONConversionDepth = '$MyITProcessModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $MyITProcessConfig -Force

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-MyITProcessModuleSettings.ps1' 107
#Region '.\Private\ModuleSettings\Get-MyITProcessModuleSettings.ps1' -1

function Get-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Gets the saved MyITProcess configuration settings

    .DESCRIPTION
        The Get-MyITProcessModuleSettings cmdlet gets the saved MyITProcess configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigPath
        Define the location to store the MyITProcess configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigFile
        Define the name of the MyITProcess configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the MyITProcess configuration file

    .EXAMPLE
        Get-MyITProcessModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-MyITProcessModuleSettings

        The default location of the MyITProcess configuration file is:
            $env:USERPROFILE\Celerium.MyITProcess\config.psd1

    .EXAMPLE
        Get-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the MyITProcess configuration file in this example is:
            C:\Celerium.MyITProcess\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Get-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [Alias('MyITProcessConfFile')]
        [string]$MyITProcessConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $MyITProcessConfig = Join-Path -Path $MyITProcessConfigPath -ChildPath $MyITProcessConfigFile
    }

    process {

        if (Test-Path -Path $MyITProcessConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $MyITProcessConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $MyITProcessConfigPath -Filename $MyITProcessConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $MyITProcessConfig ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-MyITProcessModuleSettings.ps1' 93
#Region '.\Private\ModuleSettings\Import-MyITProcessModuleSettings.ps1' -1

function Import-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Imports the MyITProcess BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-MyITProcessModuleSettings cmdlet imports the MyITProcess BaseURI, API, & JSON configuration
        information stored in the MyITProcess configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

        The MYITPROCESS_BASE_URI & MYITPROCESS_API_KEY environment variables are also supported
        and take precedence over the values stored in the configuration file

        When no base URI is defined the default base URI (https://reporting.live.myitprocess.com) is used

    .PARAMETER MyITProcessConfigPath
        Define the location to store the MyITProcess configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigFile
        Define the name of the MyITProcess configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-MyITProcessModuleSettings

        Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the MyITProcess configuration file is:
            $env:USERPROFILE\Celerium.MyITProcess\config.psd1

    .EXAMPLE
        Import-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -MyITProcessConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-MyITProcessModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the MyITProcess configuration file in this example is:
            C:\Celerium.MyITProcess\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Import-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Import-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [Alias('MyITProcessConfFile')]
        [string]$MyITProcessConfigFile = 'config.psd1'
    )

    begin {

        $MyITProcessConfig = Join-Path -Path $MyITProcessConfigPath -ChildPath $MyITProcessConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.MyITProcess/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "MyITProcessModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "MyITProcessModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $MyITProcessConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $MyITProcessConfig -ErrorAction Stop

                # Add-MyITProcessBaseURI also converts the base URI of a 1.x configuration file (.../public-api/v1)
                if ($TempConfig.MyITProcessModuleBaseUri) { Add-MyITProcessBaseURI -BaseURI $TempConfig.MyITProcessModuleBaseUri }

                if ($TempConfig.MyITProcessModuleJSONConversionDepth) {
                    Set-Variable -Name "MyITProcessModuleJSONConversionDepth" -Value ([int]$TempConfig.MyITProcessModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.MyITProcessModuleApiKey) {
                    $ApiKey = ConvertTo-SecureString $TempConfig.MyITProcessModuleApiKey
                    Set-Variable -Name "MyITProcessModuleApiKey" -Value $ApiKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.MyITProcess Module configuration loaded successfully from [ $MyITProcessConfig ]"
            }
            catch {
                Write-Warning "The Celerium.MyITProcess Module configuration at [ $MyITProcessConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $MyITProcessConfig ] run Add-MyITProcessAPIKey & Add-MyITProcessBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:MYITPROCESS_BASE_URI) {
            try { Add-MyITProcessBaseURI -BaseUri $env:MYITPROCESS_BASE_URI }
            catch { Write-Warning "The MYITPROCESS_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:MYITPROCESS_API_KEY) {
            Add-MyITProcessAPIKey -ApiKey $env:MYITPROCESS_API_KEY
        }

        # MyITProcess has a single API host, so the default base URI is used when none is defined
        if (-not (Get-Variable -Name 'MyITProcessModuleBaseUri' -Scope Global -ErrorAction SilentlyContinue)) {
            Add-MyITProcessBaseURI
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-MyITProcessModuleSettings.ps1' 137
#Region '.\Private\ModuleSettings\Initialize-MyITProcessModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-MyITProcessModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-MyITProcessModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-MyITProcessModuleSettings.ps1' -1

function Remove-MyITProcessModuleSettings {
<#
    .SYNOPSIS
        Removes the stored MyITProcess configuration folder

    .DESCRIPTION
        The Remove-MyITProcessModuleSettings cmdlet removes the MyITProcess folder and its files
        This cmdlet also has the option to remove sensitive MyITProcess variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER MyITProcessConfigPath
        Define the location of the MyITProcess configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.MyITProcess

    .PARAMETER AndVariables
        Define if sensitive MyITProcess variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-MyITProcessModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the MyITProcess configuration folder is:
            $env:USERPROFILE\Celerium.MyITProcess

    .EXAMPLE
        Remove-MyITProcessModuleSettings -MyITProcessConfigPath C:\Celerium.MyITProcess -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive MyITProcess variables exist then they are removed as well

        The location of the MyITProcess configuration folder in this example is:
            C:\Celerium.MyITProcess

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Internal/Remove-MyITProcessModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-MipModuleSettings')]
    Param (
        [Parameter()]
        [Alias('MyITProcessConfPath')]
        [string]$MyITProcessConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.MyITProcess"}else{".Celerium.MyITProcess"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $MyITProcessConfigPath)  {

            Remove-Item -Path $MyITProcessConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            If ($AndVariables) {
                Remove-MyITProcessAPIKey
                Remove-MyITProcessBaseURI
            }

            if ($WhatIfPreference -eq $false) {

                if (!(Test-Path $MyITProcessConfigPath)) {
                    Write-Output "The Celerium.MyITProcess configuration folder has been removed successfully from [ $MyITProcessConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.MyITProcess configuration folder could not be removed from [ $MyITProcessConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $MyITProcessConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-MyITProcessModuleSettings.ps1' 93
#Region '.\Public\Clients\Get-MyITProcessClient.ps1' -1

function Get-MyITProcessClient {
<#
    .SYNOPSIS
        Returns list of all clients (both active and inactive)

    .DESCRIPTION
        The Get-MyITProcessClient cmdlet invokes the GET method of the /public-api/v1/clients endpoint (Returns list of all clients (both active and inactive))

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'name', 'createdDate', 'isActive', 'deactivatedDate', 'lastReviewDate', 'lastAssignedMemberActivityDate', 'alignmentScore'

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
        'id', 'name', 'createdDate', 'isActive', 'deactivatedDate', 'lastReviewDate', 'lastAssignedMemberActivityDate', 'alignmentScore'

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
        Get-MyITProcessClient

        Returns the result of the /public-api/v1/clients endpoint

    .EXAMPLE
        Get-MyITProcessClient -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/clients endpoint

    .EXAMPLE
        Get-MyITProcessClient -FilterField 'name' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/clients endpoint whose name contains 'Example'

    .EXAMPLE
        Get-MyITProcessClient -SortField 'name' -SortDirection desc

        Returns the items of the /public-api/v1/clients endpoint sorted by name in descending order

    .EXAMPLE
        Get-MyITProcessClient -AllResults

        Returns every item from the /public-api/v1/clients endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/clients

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Clients/Get-MyITProcessClient.html
#>

    [CmdletBinding()]
    [Alias('Get-MipClient')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'name', 'createdDate', 'isActive', 'deactivatedDate', 'lastReviewDate', 'lastAssignedMemberActivityDate', 'alignmentScore')]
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
        [ValidateSet('id', 'name', 'createdDate', 'isActive', 'deactivatedDate', 'lastReviewDate', 'lastAssignedMemberActivityDate', 'alignmentScore')]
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

        $ResourceUri = "/public-api/v1/clients"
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
#EndRegion '.\Public\Clients\Get-MyITProcessClient.ps1' 200
#Region '.\Public\Findings\Get-MyITProcessFinding.ps1' -1

function Get-MyITProcessFinding {
<#
    .SYNOPSIS
        Returns list of all findings

    .DESCRIPTION
        The Get-MyITProcessFinding cmdlet invokes the GET method of the /public-api/v1/findings endpoint (Returns list of all findings)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'question.label', 'question.text', 'review.id', 'review.name', 'vcioAnswerType', 'isArchived', 'recommendationId', 'findingType'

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
        'id', 'question.label', 'question.text', 'review.id', 'review.name', 'vcioAnswerType', 'isArchived', 'recommendationId', 'findingType'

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
        Get-MyITProcessFinding

        Returns the result of the /public-api/v1/findings endpoint

    .EXAMPLE
        Get-MyITProcessFinding -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/findings endpoint

    .EXAMPLE
        Get-MyITProcessFinding -FilterField 'id' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/findings endpoint whose id contains 'Example'

    .EXAMPLE
        Get-MyITProcessFinding -SortField 'id' -SortDirection desc

        Returns the items of the /public-api/v1/findings endpoint sorted by id in descending order

    .EXAMPLE
        Get-MyITProcessFinding -AllResults

        Returns every item from the /public-api/v1/findings endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/findings

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Findings/Get-MyITProcessFinding.html
#>

    [CmdletBinding()]
    [Alias('Get-MipFinding')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'question.label', 'question.text', 'review.id', 'review.name', 'vcioAnswerType', 'isArchived', 'recommendationId', 'findingType')]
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
        [ValidateSet('id', 'question.label', 'question.text', 'review.id', 'review.name', 'vcioAnswerType', 'isArchived', 'recommendationId', 'findingType')]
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

        $ResourceUri = "/public-api/v1/findings"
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
#EndRegion '.\Public\Findings\Get-MyITProcessFinding.ps1' 200
#Region '.\Public\Initiatives\Get-MyITProcessInitiative.ps1' -1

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
#EndRegion '.\Public\Initiatives\Get-MyITProcessInitiative.ps1' 200
#Region '.\Public\Meetings\Get-MyITProcessMeeting.ps1' -1

function Get-MyITProcessMeeting {
<#
    .SYNOPSIS
        Returns list of all meetings

    .DESCRIPTION
        The Get-MyITProcessMeeting cmdlet invokes the GET method of the /public-api/v1/meetings endpoint (Returns list of all meetings)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName'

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
        'id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName'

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
        Get-MyITProcessMeeting

        Returns the result of the /public-api/v1/meetings endpoint

    .EXAMPLE
        Get-MyITProcessMeeting -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/meetings endpoint

    .EXAMPLE
        Get-MyITProcessMeeting -FilterField 'id' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/meetings endpoint whose id contains 'Example'

    .EXAMPLE
        Get-MyITProcessMeeting -SortField 'id' -SortDirection desc

        Returns the items of the /public-api/v1/meetings endpoint sorted by id in descending order

    .EXAMPLE
        Get-MyITProcessMeeting -AllResults

        Returns every item from the /public-api/v1/meetings endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/meetings

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Meetings/Get-MyITProcessMeeting.html
#>

    [CmdletBinding()]
    [Alias('Get-MipMeeting')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName')]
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
        [ValidateSet('id', 'status', 'title', 'purpose', 'startDate', 'endDate', 'location', 'summaryDescription', 'client.id', 'client.name', 'createdBy.id', 'createdBy.fullName')]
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

        $ResourceUri = "/public-api/v1/meetings"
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
#EndRegion '.\Public\Meetings\Get-MyITProcessMeeting.ps1' 200
#Region '.\Public\Recommendations\Get-MyITProcessRecommendation.ps1' -1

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
#EndRegion '.\Public\Recommendations\Get-MyITProcessRecommendation.ps1' 256
#Region '.\Public\Reviews\Get-MyITProcessReview.ps1' -1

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
#EndRegion '.\Public\Reviews\Get-MyITProcessReview.ps1' 254
#Region '.\Public\Users\Get-MyITProcessUser.ps1' -1

function Get-MyITProcessUser {
<#
    .SYNOPSIS
        Returns list of all active users

    .DESCRIPTION
        The Get-MyITProcessUser cmdlet invokes the GET method of the /public-api/v1/users endpoint (Returns list of all active users)

    .PARAMETER FilterField
        Filter by a field of the returned items

        Use 'field.fieldProperty' to filter by a property of a nested object, such as client.name

        Used with -FilterPredicate & -FilterCondition

        Allowed values:
        'id', 'firstName', 'lastName', 'roleName', 'lastLoginDate'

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
        'id', 'firstName', 'lastName', 'roleName', 'lastLoginDate'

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
        Get-MyITProcessUser

        Returns the result of the /public-api/v1/users endpoint

    .EXAMPLE
        Get-MyITProcessUser -Page 2 -PageSize 10

        Returns the second page of 10 items from the /public-api/v1/users endpoint

    .EXAMPLE
        Get-MyITProcessUser -FilterField 'id' -FilterPredicate contains -FilterCondition 'Example'

        Returns the items of the /public-api/v1/users endpoint whose id contains 'Example'

    .EXAMPLE
        Get-MyITProcessUser -SortField 'id' -SortDirection desc

        Returns the items of the /public-api/v1/users endpoint sorted by id in descending order

    .EXAMPLE
        Get-MyITProcessUser -AllResults

        Returns every item from the /public-api/v1/users endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /public-api/v1/users

    .LINK
        https://celerium.github.io/Celerium.MyITProcess/site/Users/Get-MyITProcessUser.html
#>

    [CmdletBinding()]
    [Alias('Get-MipUser')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('id', 'firstName', 'lastName', 'roleName', 'lastLoginDate')]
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
        [ValidateSet('id', 'firstName', 'lastName', 'roleName', 'lastLoginDate')]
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

        $ResourceUri = "/public-api/v1/users"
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
#EndRegion '.\Public\Users\Get-MyITProcessUser.ps1' 200

