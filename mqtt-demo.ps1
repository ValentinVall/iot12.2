# Semantic IoT - MQTT Demo Publisher (PowerShell)
# Sends test data to simulate IoT sensors

param(
    [string]$MqttHost = "localhost",
    [int]$MqttPort = 1883,
    [int]$IntervalSeconds = 10
)

# Function to publish MQTT message
function Publish-MqttMessage {
    param(
        [string]$Topic,
        [string]$Message
    )
    
    try {
        $null = & mosquitto_pub -h $MqttHost -p $MqttPort -t $Topic -m $Message
        Write-Host "📤 $Topic = $Message" -ForegroundColor Green
    }
    catch {
        Write-Host "❌ Error publishing to $Topic : $_" -ForegroundColor Red
    }
}

Write-Host "`n`n🚀 Semantic IoT - MQTT Demo Data Publisher" -ForegroundColor Cyan
Write-Host "Mosquitto: $MqttHost`:$MqttPort" -ForegroundColor Yellow
Write-Host "Interval: $IntervalSeconds seconds" -ForegroundColor Yellow
Write-Host ""

$counter = 0
while ($true) {
    $counter++
    Write-Host "`n=== ITERATION $counter ===" -ForegroundColor Cyan
    
    # Temperature (20-25°C)
    $temp = 20 + (Get-Random -Minimum 0 -Maximum 6)
    Publish-MqttMessage "home/climate/temp" "$temp.5"
    
    # Humidity (40-60%)
    $humidity = 40 + (Get-Random -Minimum 0 -Maximum 21)
    Publish-MqttMessage "home/climate/humidity" $humidity.ToString()
    
    # Door (OPEN/CLOSED)
    $door = @("OPEN", "CLOSED")[(Get-Random -Minimum 0 -Maximum 2)]
    Publish-MqttMessage "home/security/door" $door
    
    # Battery (60-100%)
    $battery = 60 + (Get-Random -Minimum 0 -Maximum 41)
    Publish-MqttMessage "home/security/battery" $battery.ToString()
    
    # HVAC Power (ON/OFF)
    $hvac = @("ON", "OFF")[(Get-Random -Minimum 0 -Maximum 2)]
    Publish-MqttMessage "home/hvac/power" $hvac
    
    # Security Lighting (ON/OFF)
    $light = @("ON", "OFF")[(Get-Random -Minimum 0 -Maximum 2)]
    Publish-MqttMessage "home/security/light" $light
    
    Write-Host ""
    Write-Host "✅ Data sent. Next in $IntervalSeconds seconds (Ctrl+C to stop)" -ForegroundColor Yellow
    Start-Sleep -Seconds $IntervalSeconds
}
