<#
.SYNOPSIS
    Authenticates to Microsoft Graph API via OAuth 2.0 Client Credentials
    and retrieves user details and group memberships.
.NOTES
    Set environment variables GRAPH_TENANT_ID, GRAPH_CLIENT_ID, and GRAPH_CLIENT_SECRET
    before running.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$UserPrincipalName
)

$ErrorActionPreference = "Stop"

# Read credentials from environment variables
$TenantId     = $env:GRAPH_TENANT_ID
$ClientId     = $env:GRAPH_CLIENT_ID
$ClientSecret = $env:GRAPH_CLIENT_SECRET

if (-not ($TenantId -and $ClientId -and $ClientSecret)) {
    throw "Missing required environment variables: GRAPH_TENANT_ID, GRAPH_CLIENT_ID, or GRAPH_CLIENT_SECRET."
}

function Get-GraphAccessToken {
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    $body = @{
        client_id     = $ClientId
        scope         = "https://graph.microsoft.com/.default"
        client_secret = $ClientSecret
        grant_type    = "client_credentials"
    }

    $response = Invoke-RestMethod -Method Post -Uri $tokenUrl -Body $body -ContentType "application/x-www-form-urlencoded"
    return $response.access_token
}

try {
    $accessToken = Get-GraphAccessToken
    $headers = @{
        Authorization = "Bearer $accessToken"
        ConsistencyLevel = "eventual"
    }

    # Fetch user profile with selected attributes
    $encodedUpn = [System.Uri]::EscapeDataString($UserPrincipalName)
    $userUrl    = "https://graph.microsoft.com/v1.0/users/$encodedUpn?`$select=id,displayName,userPrincipalName,accountEnabled"
    $user       = Invoke-RestMethod -Method Get -Uri $userUrl -Headers $headers

    # Fetch direct group memberships
    $groupsUrl  = "https://graph.microsoft.com/v1.0/users/$($user.id)/memberOf?`$select=id,displayName,groupTypes,securityEnabled"
    $groupsResp = Invoke-RestMethod -Method Get -Uri $groupsUrl -Headers $headers

    # Normalize array output and return structured object
    $result = [PSCustomObject]@{
        DisplayName    = $user.displayName
        UPN            = $user.userPrincipalName
        AccountEnabled = $user.accountEnabled
        GroupCount     = @($groupsResp.value).Count
        Groups         = @($groupsResp.value | ForEach-Object { $_.displayName })
    }

    $result | ConvertTo-Json -Depth 4
}
catch {
    Write-Error "Graph API execution failed for '$UserPrincipalName': $($_.Exception.Message)"
    exit 1
}
