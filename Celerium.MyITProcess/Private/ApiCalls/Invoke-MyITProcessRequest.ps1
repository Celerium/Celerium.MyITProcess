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
