param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("resume", "suspend")]
    [string]$Action,

    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,

    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory = $true)]
    [string]$CapacityName
)

# Authenticate using Managed Identity
Connect-AzAccount -Identity

# Ensure correct subscription context
Set-AzContext -SubscriptionId $SubscriptionId

# Get ARM token
$token = (Get-AzAccessToken -ResourceUrl "https://management.azure.com/").Token

$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type"  = "application/json"
}

$apiVersion = "2023-11-01"

$resumeUrl  = "https://management.azure.com/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.Fabric/capacities/$CapacityName/resume?api-version=$apiVersion"

$suspendUrl = "https://management.azure.com/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.Fabric/capacities/$CapacityName/suspend?api-version=$apiVersion"

$dayOfWeek = (Get-Date).DayOfWeek

if ($dayOfWeek -ne "Saturday" -and $dayOfWeek -ne "Sunday") {

    if ($Action -eq "resume") {
        Invoke-RestMethod -Method POST -Uri $resumeUrl -Headers $headers
        Write-Output "Fabric capacity '$CapacityName' resumed successfully."
    }

    if ($Action -eq "suspend") {
        Invoke-RestMethod -Method POST -Uri $suspendUrl -Headers $headers
        Write-Output "Fabric capacity '$CapacityName' suspended successfully."
    }

} else {
    Write-Output "Weekend – no action taken."
}
