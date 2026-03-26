#!/bin/bash
# Semantic IoT - MQTT Demo Publisher
# Sends test data to simulate IoT sensors

MQTT_HOST="localhost"
MQTT_PORT="1883"

echo "🚀 Отправляю тестовые данные в MQTT..."
echo "Mosquitto: $MQTT_HOST:$MQTT_PORT"
echo ""

# Функция для отправки значения через MQTT
publish() {
    local topic=$1
    local value=$2
    echo "📤 Publishing: $topic = $value"
    mosquitto_pub -h $MQTT_HOST -p $MQTT_PORT -t "$topic" -m "$value"
    sleep 1
}

# Цикл отправки данных
counter=0
while true; do
    counter=$((counter + 1))
    echo ""
    echo "=== ИТЕРАЦИЯ $counter ==="
    
    # Температура (20-25°C)
    temp=$((20 + RANDOM % 6))
    publish "home/climate/temp" "$temp.5"
    
    # Влажность (40-60%)
    humidity=$((40 + RANDOM % 21))
    publish "home/climate/humidity" "$humidity"
    
    # Дверь (OPEN/CLOSED)
    door=$([ $((RANDOM % 2)) -eq 0 ] && echo "OPEN" || echo "CLOSED")
    publish "home/security/door" "$door"
    
    # Батарея (60-100%)
    battery=$((60 + RANDOM % 41))
    publish "home/security/battery" "$battery"
    
    # Кондиционирование (ON/OFF)
    hvac=$([ $((RANDOM % 2)) -eq 0 ] && echo "ON" || echo "OFF")
    publish "home/hvac/power" "$hvac"
    
    # Освещение (ON/OFF)
    light=$([ $((RANDOM % 2)) -eq 0 ] && echo "ON" || echo "OFF")
    publish "home/security/light" "$light"
    
    echo ""
    echo "✅ Данные отправлены. Следующая отправка через 10 сек..."
    echo "Нажми Ctrl+C для остановки"
    sleep 10
done
