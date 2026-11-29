function Get-DattoRMMActivityLog {
<#
    .SYNOPSIS
        Fetches the activity logs

    .DESCRIPTION
        The Get-DattoRMMActivityLog cmdlet invokes the GET method of the /v2/activity-logs endpoint (Fetches the activity logs)

        By default the API returns the activity logs of the last 15 minutes, use -From & -Until to define another time range

    .PARAMETER Size
        Specifies the number of records to be returned

    .PARAMETER Order
        Specifies the order in which records should be returned based on their creation date

        Allowed values:
        'asc', 'desc'

    .PARAMETER SearchAfter
        Acts as a pointer to determine the starting point for returning records from the database. It is not advised to set this parameter manually. Instead, it is recommended to utilize the 'prevPage' and 'nextPage' URLs that are returned in the response where this parameter in already included.

    .PARAMETER Page
        Defines the page number to return, the first page is page 0

        Allowed values:
        'next', 'previous'

    .PARAMETER From
        Defines the UTC start date for fetching data. By default API returns logs from last 15 minutes. Format: yyyy-MM-ddTHH:mm:ssZ

        The date is converted to UTC & sent in the format yyyy-MM-ddTHH:mm:ssZ

    .PARAMETER Until
        Defines the UTC end date for fetching data. Format: yyyy-MM-ddTHH:mm:ssZ

        The date is converted to UTC & sent in the format yyyy-MM-ddTHH:mm:ssZ

    .PARAMETER Entities
        Filters the returned activity logs based on their type. It can take multiple values separated by comma

        Allowed values:
        'device', 'user'

    .PARAMETER Categories
        Filters the returned activity logs based on their category. It can take multiple values separated by comma

    .PARAMETER Actions
        Filters the returned activity logs based on their action. It can take multiple values separated by comma

    .PARAMETER SiteIds
        Filters the returned activity logs based on the site they were created in. It can take multiple values separated by comma

    .PARAMETER UserIds
        Filters the returned activity logs based on the user they are associated with. It can take multiple values separated by comma

    .PARAMETER SearchQuery
        Enter queries using single words, phrases, terms containing wildcards or boolean operators, fuzzy searches, grouped searches, or special characters. See Activity Log for more details.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Get-DattoRMMActivityLog

        Returns the result of the /v2/activity-logs endpoint

    .EXAMPLE
        Get-DattoRMMActivityLog -AllResults

        Returns every item from the /v2/activity-logs endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v2/activity-logs

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/ActivityLogs/Get-DattoRMMActivityLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [int64]$Size,

        [Parameter(Mandatory = $false)]
        [ValidateSet('asc', 'desc')]
        [string]$Order,

        [Parameter(Mandatory = $false)]
        [string[]]$SearchAfter,

        [Parameter(Mandatory = $false)]
        [ValidateSet('next', 'previous')]
        [string]$Page,

        [Parameter(Mandatory = $false)]
        [datetime]$From,

        [Parameter(Mandatory = $false)]
        [datetime]$Until,

        [Parameter(Mandatory = $false)]
        [ValidateSet('device', 'user')]
        [string[]]$Entities,

        [Parameter(Mandatory = $false)]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [string[]]$Actions,

        [Parameter(Mandatory = $false)]
        [int64[]]$SiteIds,

        [Parameter(Mandatory = $false)]
        [int64[]]$UserIds,

        [Parameter(Mandatory = $false)]
        [string]$SearchQuery,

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

        $ResourceUri = "/v2/activity-logs"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Invoke-DattoRMMRequest @InvokeParams

    }

    end {}

}
