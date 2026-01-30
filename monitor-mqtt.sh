#!/bin/bash
# SenseHub Real-time MQTT Monitor

SERVER="${MQTT_HOST:-localhost}"
PORT="${MQTT_PORT:-42883}"
USER="${MQTT_USER:-sensor}"
PASS="${MQTT_PASSWORD:-changeme}"

echo "📡 MQTT Monitor - Press Ctrl+C to stop"
echo "======================================"
echo ""
echo "Listening on: $SERVER:$PORT"
echo "Topics: All (#)"
echo ""

mosquitto_sub -h $SERVER -p $PORT -u $USER -P $PASS -t '#' -v
