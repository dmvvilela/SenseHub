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

| Username | Password | Purpose |
|----------|----------|---------|
| `test` | `test123` | Testing and development |
| `admin` | `admin123` | Administrative tasks |
| `sensor` | (see output.txt) | ESP32 devices |

## Testing Commands

### 1. Test Connection & Authentication:
```bash
mosquitto_pub -h 65.109.89.213 -p 42883 -u test -P test123 -t "test/hello" -m "Hello from local!"
```

### 2. Subscribe to All Messages:
```bash
mosquitto_sub -h 65.109.89.213 -p 42883 -u test -P test123 -t '#'
```

### 3. Send ESP32-like Sensor Data:
```bash
mosquitto_pub -h 65.109.89.213 -p 42883 -u test -P test123 -t "sensors/test_device/data" -m '{
  "timestamp": 1721500000,
  "temperature": 23.5,
  "humidity": 45.2,
  "device_id": "test_device",
  "rssi": -67
}'
```

### 4. Monitor Specific Device:
```bash
mosquitto_sub -h 65.109.89.213 -p 42883 -u test -P test123 -t "sensors/+/data"
```

## ESP32 Topics Structure

- **Data**: `sensors/{device_id}/data`
- **Status**: `sensors/{device_id}/status` 
- **Telemetry**: `esp32/{device_id}/telemetry`

## Testing with MQTT Explorer (Windows/GUI)

1. **Host**: `65.109.89.213`
2. **Port**: `42883`
3. **Username**: `test`
4. **Password**: `test123`
5. **Protocol**: `mqtt://` (not mqtts:// since TLS is disabled for testing)

## Verify Data Pipeline

After sending messages, check:
1. **Telegraf logs**: `docker compose logs -f telegraf`
2. **InfluxDB**: Query data at http://65.109.89.213:42086
3. **Grafana**: Create dashboards at http://65.109.89.213:42001

## Troubleshooting

- **Connection refused**: Check firewall (port 42883)
- **Authentication failed**: Verify username/password
- **Protocol error**: Ensure using `mqtt://` not `mqtts://`
