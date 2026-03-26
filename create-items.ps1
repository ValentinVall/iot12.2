# Create Items via REST API for Semantic IoT
param(
    [string]$BaseUrl = "http://localhost:8080/rest/items"
)

function New-OpenHABItem {
    param(
        [string]$Name,
        [string]$Type,
        [string]$Label,
        [string]$Category
    )
    
    $body = @{
        type = $Type
        name = $Name
        label = $Label
        category = $Category
    } | ConvertTo-Json
    
    try {
        Invoke-RestMethod -Uri "$BaseUrl/$Name" -Method Put `
            -Headers @{"Content-Type"="application/json"} `
            -Body $body | Out-Null
        Write-Host "OK $Name" -ForegroundColor Green
    }
    catch {
        Write-Host "ERROR $Name" -ForegroundColor Red
    }
}

Write-Host "Creating Items..." -ForegroundColor Cyan

# Climate
New-OpenHABItem "Climate_Temperature" "Number:Temperature" "Temperature" "temperature"
New-OpenHABItem "Climate_Humidity" "Number:Dimensionless" "Humidity" "humidity"

# HVAC
New-OpenHABItem "HVAC_Power_Module" "Switch" "HVAC" "switch"

# Security
New-OpenHABItem "Security_Door_Sensor" "Contact" "Door" "door"
New-OpenHABItem "Security_Device_Battery" "Number:Dimensionless" "Battery" "battery"
New-OpenHABItem "Security_Lighting" "Switch" "Light" "light"

# Status
New-OpenHABItem "Climate_Status" "String" "Status" "status"

# Groups
New-OpenHABItem "Building_Climate_Sensors" "Group" "Climate Sensors" "climate"
New-OpenHABItem "Building_Climate_System" "Group" "Climate System" "climate"
New-OpenHABItem "Building_HVAC_Actuators" "Group" "HVAC" "fan"
New-OpenHABItem "Building_Security_System" "Group" "Security" "lock"
New-OpenHABItem "Building_Security_Sensors" "Group" "Sensors" "sensor"

Write-Host "Done!" -ForegroundColor Green
