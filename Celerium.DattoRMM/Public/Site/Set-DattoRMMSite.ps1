function Set-DattoRMMSite {
<#
    .SYNOPSIS
        Updates the site identified by the given site Uid

    .DESCRIPTION
        The Set-DattoRMMSite cmdlet invokes the POST method of the /v2/site/{siteUid} endpoint (Updates the site identified by the given site Uid)

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER SiteUid
        The UID of the site

    .PARAMETER Name
        The name of the item

    .PARAMETER Description
        The description of the site

    .PARAMETER Notes
        The notes of the site

    .PARAMETER OnDemand
        Creates an on-demand site

    .PARAMETER SplashtopAutoInstall
        Installs Splashtop automatically on the devices of the site

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMSite -SiteUid '00000000-0000-0000-0000-000000000000' -Name 'Example' -WhatIf

        Shows the POST request to the /v2/site/{siteUid} endpoint without sending it

    .EXAMPLE
        Set-DattoRMMSite -SiteUid '00000000-0000-0000-0000-000000000000' -Data $Body -WhatIf

        Shows the POST request with the request body defined in $Body without sending it

    .NOTES
        Endpoint : POST /v2/site/{siteUid}

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Site/Set-DattoRMMSite.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Parameters', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Parameters')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$SiteUid,

        [Parameter(Mandatory = $true, ParameterSetName = 'Parameters')]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [string]$Description,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [Alias('Note')]
        [string]$Notes,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [switch]$OnDemand,

        [Parameter(Mandatory = $false, ParameterSetName = 'Parameters')]
        [switch]$SplashtopAutoInstall,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'Data')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v2/site/$([System.Uri]::EscapeDataString($SiteUid))"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'SiteUid', 'Name', 'Description', 'Notes', 'OnDemand', 'SplashtopAutoInstall', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Name')) { $HasData = $true; $RequestData['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Description')) { $HasData = $true; $RequestData['description'] = $Description }
            if ($PSBoundParameters.ContainsKey('Notes')) { $HasData = $true; $RequestData['notes'] = $Notes }
            if ($PSBoundParameters.ContainsKey('OnDemand')) { $HasData = $true; $RequestData['onDemand'] = $OnDemand.IsPresent }
            if ($PSBoundParameters.ContainsKey('SplashtopAutoInstall')) { $HasData = $true; $RequestData['splashtopAutoInstall'] = $SplashtopAutoInstall.IsPresent }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
