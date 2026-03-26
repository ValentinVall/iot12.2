# Simple MQTT Publisher for Demo using Docker
param(
    [int]$Interval = 8
)

$broker_host = "localhost"
$broker_port = 1883

Write-Host "`n>>> Starting MQTT Demo Publisher for Semantic IoT`n" -ForegroundColor Cyan

$i = 0
while ($true) {
    $i++
    Write-Host "Iteration $i at $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Yellow
    
    # Climate data
    $temp = 20 + (Get-Random -Minimum 0 -Maximum 6)
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/climate/temp" -m "$temp.5" | Out-Null
    Write-Host "  Temp: $temp.5"
    
    $humidity = 40 + (Get-Random -Minimum 0 -Maximum 21)
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/climate/humidity" -m "$humidity" | Out-Null
    Write-Host "  Humidity: $humidity"
    
    # Security data
    $doorIdx = Get-Random -Minimum 0 -Maximum 2
    $doors = @("OPEN", "CLOSED")
    $door = $doors[$doorIdx]
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/security/door" -m "$door" | Out-Null
    Write-Host "  Door: $door"
    
    $battery = 60 + (Get-Random -Minimum 0 -Maximum 41)
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/security/battery" -m "$battery" | Out-Null
    Write-Host "  Battery: $battery%"
    
    # Controls
    $hvacIdx = Get-Random -Minimum 0 -Maximum 2
    $hvacs = @("ON", "OFF")
    $hvac = $hvacs[$hvacIdx]
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/hvac/power" -m "$hvac" | Out-Null
    Write-Host "  HVAC: $hvac"
    
    $lightIdx = Get-Random -Minimum 0 -Maximum 2
    $lights = @("ON", "OFF")
    $light = $lights[$lightIdx]
    docker exec iot_mosquitto mosquitto_pub -h $broker_host -p $broker_port -t "home/security/light" -m "$light" | Out-Null
    Write-Host "  Light: $light"
    
    Write-Host "  >>> Next in $Interval seconds (Ctrl+C to stop)`n"
    Start-Sleep -Seconds $Interval
}
