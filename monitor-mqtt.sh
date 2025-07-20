#!/bin/bash
# Real-time MQTT Monitor with Secure Authentication

echo "📡 MQTT Monitor - Press Ctrl+C to stop"
echo "======================================"
echo ""
echo "Listening on: 65.109.89.213:8883"
echo "Topics: All (#)"
echo "User: test (secure password)"
echo ""

mosquitto_sub -h 65.109.89.213 -p 8883 -u test -P 'uJgfFHeq6QbKghzc1tB7dmGOBkM=' -t '#' -v
