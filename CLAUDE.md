# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SenseHub - Dockerized IoT sensor monitoring stack that collects data from ESP32 devices via MQTT, stores in InfluxDB, and visualizes in Grafana. Optional log aggregation via Graylog.

## Architecture

```
ESP32 Devices ──► Mosquitto (MQTT:42883) ──► Telegraf ──► InfluxDB (:42086) ──► Grafana (:42001)
                                                │
                                                └──► Graylog (:42091)
                                                        ├── MongoDB
                                                        └── OpenSearch
```

## Common Commands

```bash
# Start/stop stack
./start.sh
./stop.sh
docker compose up -d
docker compose down

# Check health
docker compose ps
docker compose logs -f [service-name]

# Test MQTT
./test-mqtt.sh
./monitor-mqtt.sh

# Manual MQTT test
mosquitto_pub -h localhost -p 42883 -u sensor -P "password" -t "test/hello" -m '{"message":"hello"}'
```

## Configuration Files

- `docker-compose.yml` - All services, healthchecks, environment variables
- `.env` - Credentials (copy from `.env.example`)
- `telegraf/telegraf.conf` - MQTT→InfluxDB pipeline, topic parsing, field type conversion
- `mosquitto/conf/mosquitto.conf` - MQTT broker settings
- `mosquitto/conf/passwd` - MQTT user credentials (hashed)
- `grafana/provisioning/datasources/influxdb.yml` - Grafana↔InfluxDB connection
- `grafana/provisioning/dashboards/iot-sensors.json` - Pre-built dashboard

## Key Patterns

**Environment Variables**: All secrets use `${VAR}` syntax in docker-compose.yml and config files. Never hardcode credentials.

**MQTT Topics**:
- `sensors/{device_id}/data` - Sensor readings
- `sensors/{device_id}/status` - Device status
- `esp32/{device_id}/telemetry` - System telemetry

**JSON Payload Structure**:
```json
{"timestamp": 1704067200, "device_id": "esp32_01", "temperature": 23.5, "humidity": 45.2, "rssi": -67, "uptime": 3600, "free_heap": 123456}
```

**Telegraf Field Types**: Defined in `telegraf.conf` processor - temperature/humidity/pressure→float, rssi/uptime/free_heap→integer.

## Service Dependencies

Services use `condition: service_healthy` to ensure proper startup order:
1. Mosquitto, MongoDB, OpenSearch (no deps)
2. InfluxDB (no deps)
3. Telegraf (waits for Mosquitto + InfluxDB)
4. Grafana (waits for InfluxDB)
5. Graylog (waits for MongoDB + OpenSearch)

## Adding New Sensors

1. Update `telegraf.conf` topic subscriptions and field type conversions
2. Add Grafana dashboard panels in `iot-sensors.json` or via UI
3. ESP32 code example in `examples/esp32/iot_sensor.ino`
