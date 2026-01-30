#!/bin/bash
# SenseHub MQTT Testing Script

SERVER="${MQTT_HOST:-localhost}"
PORT="${MQTT_PORT:-42883}"
USER="${MQTT_USER:-sensor}"
PASS="${MQTT_PASSWORD:-changeme}"

echo "🧪 SenseHub MQTT Testing"
echo "========================================="
echo ""
echo "🔗 Server: $SERVER:$PORT"
echo ""

echo "🔐 Testing MQTT Authentication:"
echo ""

echo "1. Testing connection..."
mosquitto_pub -h $SERVER -p $PORT -u $USER -P $PASS -t "test/local" -m "Hello from local machine!" && echo "✅ Connection works!" || echo "❌ Connection failed"

echo ""
echo "2. Testing ESP32 sensor data format..."
mosquitto_pub -h $SERVER -p $PORT -u $USER -P $PASS -t "sensors/local_test/data" -m '{
  "timestamp": '"$(date +%s)"',
  "temperature": 22.5,
  "humidity": 55.2,
  "device_id": "local_test",
  "rssi": -45,
  "voltage": 3.3,
  "free_heap": 123456,
  "uptime": 3600
}' && echo "✅ ESP32 format test successful!" || echo "❌ ESP32 format test failed"

echo ""
echo "3. Testing without authentication (should fail)..."
mosquitto_pub -h $SERVER -p $PORT -t "test/noauth" -m "No auth test" && echo "❌ Security issue - no auth allowed!" || echo "✅ Authentication properly required!"

echo ""
echo "📊 To monitor messages, run:"
echo "   mosquitto_sub -h $SERVER -p $PORT -u $USER -P $PASS -t '#'"
