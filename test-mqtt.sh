#!/bin/bash
# MQTT Testing Script with Plain MQTT (Port 1883)

SERVER="65.109.89.213"
PORT="1883"
ADMIN_USER="admin"
ADMIN_PASS="XhVpKd6215miIl2Zl2+d9SLXpbSdt752"
TEST_USER="test"
TEST_PASS="uJgfFHeq6QbKghzc1tB7dmGOBkM="

echo "🧪 MQTT IoT Stack Testing with Plain MQTT"
echo "========================================="
echo ""
echo "🔗 Server: $SERVER:$PORT (Plain MQTT - No TLS)"
echo ""

echo "🔐 Testing MQTT Authentication:"
echo ""

echo "1. Testing with 'test' user..."
mosquitto_pub -h $SERVER -p $PORT -u $TEST_USER -P $TEST_PASS -t "test/local" -m "Hello from local machine!" && echo "✅ Test user works!" || echo "❌ Test user failed"

echo ""
echo "2. Testing with 'admin' user..."
mosquitto_pub -h $SERVER -p $PORT -u $ADMIN_USER -P $ADMIN_PASS -t "admin/status" -m "Admin connection from $(whoami)@$(hostname)" && echo "✅ Admin user works!" || echo "❌ Admin user failed"

echo ""
echo "3. Testing ESP32 sensor data format..."
mosquitto_pub -h $SERVER -p $PORT -u $TEST_USER -P $TEST_PASS -t "sensors/local_test/data" -m '{
  "timestamp": $(date +%s),
  "temperature": 22.5,
  "humidity": 55.2,
  "device_id": "local_test",
  "rssi": -45,
  "voltage": 3.3,
  "free_heap": 123456,
  "uptime": 3600
}' && echo "✅ ESP32 format test successful!" || echo "❌ ESP32 format test failed"

echo ""
echo "4. Testing without authentication (should fail)..."
mosquitto_pub -h $SERVER -p $PORT -t "test/noauth" -m "No auth test" && echo "❌ Security issue - no auth allowed!" || echo "✅ Authentication properly required!"

echo ""
echo "📊 To monitor messages, run:"
echo "   mosquitto_sub -h $SERVER -p $PORT -u $TEST_USER -P $TEST_PASS -t '#'"
