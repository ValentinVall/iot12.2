#!/usr/bin/env bash
# Create Items via REST API for Semantic IoT

BASE_URL="http://localhost:8080/rest/items"

echo "Creating items..."

# Function to create item
create_item() {
    local name=$1
    local type=$2
    local label=$3
    local category=$4
    
    echo "Creating: $name"
    curl -s -X PUT "$BASE_URL/$name" \
        -H "Content-Type: application/json" \
        -d "{
            \"type\": \"$type\",
            \"name\": \"$name\",
            \"label\": \"$label\",
            \"category\": \"$category\"
        }"
    echo ""
}

# Create climate items
create_item "Climate_Temperature" "Number:Temperature" "Температура" "temperature"
create_item "Climate_Humidity" "Number:Dimensionless" "Влажность" "humidity"

# Create HVAC items
create_item "HVAC_Power_Module" "Switch" "Кондиционирование" "switch"

# Create security items
create_item "Security_Door_Sensor" "Contact" "Входная дверь" "door"
create_item "Security_Device_Battery" "Number:Dimensionless" "Батарея датчика" "battery"
create_item "Security_Lighting" "Switch" "Аварийное освещение" "light"

# Create status item
create_item "Climate_Status" "String" "Статус климата" "status"

# Create groups
create_item "Building_Climate_Sensors" "Group" "Климатические датчики" "climate"
create_item "Building_Climate_System" "Group" "Система климата" "climate"
create_item "Building_HVAC_Actuators" "Group" "HVAC система" "fan"
create_item "Building_Security_System" "Group" "Система безопасности" "lock"
create_item "Building_Security_Sensors" "Group" "Датчики безопасности" "sensor"

echo "✅ All items created!"
