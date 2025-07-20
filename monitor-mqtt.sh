#!/bin/bash
# Real-time MQTT Monitor with Plain MQTT

echo "📡 MQTT Monitor - Press Ctrl+C to stop"
echo "======================================"
echo ""
echo "Listening on: 65.109.89.213:1883 (Plain MQTT)"
echo "Topics: All (#)"
echo "User: test"
echo ""

mosquitto_sub -h 65.109.89.213 -p 1883 -u test -P 'uJgfFHeq6QbKghzc1tB7dmGOBkM=' -t '#' -v
