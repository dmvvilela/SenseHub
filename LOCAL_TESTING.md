# Local MQTT Testing Guide

## Prerequisites

Install MQTT client tools on your local machine:

### Ubuntu/Debian:
```bash
sudo apt update && sudo apt install mosquitto-clients
```

### macOS:
```bash
brew install mosquitto
```

### Windows:
Download MQTT Explorer: http://mqtt-explorer.com/
Or use mosquitto clients: https://mosquitto.org/download/

## Authentication Credentials

Configure credentials via environment variables or `.env` file:

| Variable | Description |
|----------|-------------|
| `MQTT_HOST` | Server hostname/IP (default: localhost) |
| `MQTT_PORT` | MQTT port (default: 42883) |
| `MQTT_USER` | MQTT username (default: sensor) |
| `MQTT_PASSWORD` | MQTT password |

## Testing Commands

### 1. Test Connection & Authentication:
```bash
mosquitto_pub -h localhost -p 42883 -u sensor -P "your-password" -t "test/hello" -m "Hello from local!"
```

### 2. Subscribe to All Messages:
```bash
mosquitto_sub -h localhost -p 42883 -u sensor -P "your-password" -t '#'
```

### 3. Send ESP32-like Sensor Data:
```bash
mosquitto_pub -h localhost -p 42883 -u sensor -P "your-password" -t "sensors/test_device/data" -m '{
  "timestamp": 1721500000,
  "temperature": 23.5,
  "humidity": 45.2,
  "device_id": "test_device",
  "rssi": -67
}'
```

### 4. Monitor Specific Device:
```bash
mosquitto_sub -h localhost -p 42883 -u sensor -P "your-password" -t "sensors/+/data"
```

## ESP32 Topics Structure

- **Data**: `sensors/{device_id}/data`
- **Status**: `sensors/{device_id}/status`
- **Telemetry**: `esp32/{device_id}/telemetry`

## Testing with MQTT Explorer (Windows/GUI)

1. **Host**: `localhost` (or your server IP)
2. **Port**: `42883`
3. **Username**: `sensor`
4. **Password**: (from your .env file)
5. **Protocol**: `mqtt://`

## Verify Data Pipeline

After sending messages, check:
1. **Telegraf logs**: `docker compose logs -f telegraf`
2. **InfluxDB**: Query data at http://localhost:42086
3. **Grafana**: Create dashboards at http://localhost:42001

## Troubleshooting

- **Connection refused**: Check firewall (port 42883)
- **Authentication failed**: Verify username/password
- **Protocol error**: Ensure using `mqtt://` not `mqtts://`
