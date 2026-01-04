# IoT Monitoring Stack

Complete dockerized IoT monitoring solution with MQTT, time-series storage, log aggregation, and visualization.

## Architecture

```
ESP32 Devices ──► Mosquitto (MQTT) ──► Telegraf ──► InfluxDB ──► Grafana
                                          │
                                          └──► Graylog (Logs)
                                                  ├── MongoDB
                                                  └── OpenSearch
```

### Services

| Service | Purpose | Port |
|---------|---------|------|
| Mosquitto | MQTT message broker | 42883 |
| Telegraf | Data pipeline (MQTT → InfluxDB) | - |
| InfluxDB | Time-series database | 42086 |
| Grafana | Dashboards & visualization | 42001 |
| Graylog | Log aggregation & search | 42091 |
| MongoDB | Graylog metadata store | - |
| OpenSearch | Graylog search backend | - |

## Quick Start

### 1. Configure Environment

```bash
# Copy the example environment file
cp .env.example .env

# Edit with your credentials
nano .env
```

Required variables in `.env`:
- `MQTT_SENSOR_USER` / `MQTT_SENSOR_PASSWORD` - MQTT credentials for devices
- `INFLUXDB_ADMIN_PASSWORD` / `INFLUXDB_TOKEN` - InfluxDB authentication
- `GRAFANA_ADMIN_PASSWORD` - Grafana admin password
- `MONGO_INITDB_ROOT_USERNAME` / `MONGO_INITDB_ROOT_PASSWORD` - MongoDB auth
- `GRAYLOG_PASSWORD_SECRET` / `GRAYLOG_ROOT_PASSWORD_SHA2` - Graylog auth

### 2. Generate Graylog Password Hash

```bash
# Generate a secret (minimum 16 characters)
pwgen -N 1 -s 96

# Generate SHA256 hash of your admin password
echo -n "your-admin-password" | sha256sum | cut -d" " -f1
```

### 3. Start the Stack

```bash
./start.sh
# or
docker compose up -d
```

### 4. Verify Services

```bash
# Check container health
docker compose ps

# View logs
docker compose logs -f
```

### 5. Access Services

- **Grafana**: http://localhost:42001 (admin / your password)
- **InfluxDB**: http://localhost:42086 (admin / your password)
- **Graylog**: http://localhost:42091 (admin / your password)
- **MQTT**: localhost:42883 (sensor / your password)

## ESP32 Configuration

Connect your ESP32 devices to the MQTT broker:

| Setting | Value |
|---------|-------|
| Host | your-server-ip |
| Port | 42883 |
| Username | sensor |
| Password | (from .env) |

### MQTT Topics

- `sensors/{device_id}/data` - Sensor readings
- `sensors/{device_id}/status` - Device status
- `esp32/{device_id}/telemetry` - System telemetry
- `test/+` - Testing

### Sample JSON Payload

```json
{
  "timestamp": 1704067200,
  "device_id": "esp32_01",
  "temperature": 23.5,
  "humidity": 45.2,
  "pressure": 1013.25,
  "rssi": -67,
  "uptime": 3600,
  "free_heap": 123456
}
```

## Grafana Dashboard

A pre-configured IoT sensor dashboard is included with:
- Temperature & humidity time-series charts
- WiFi signal strength (RSSI) gauge
- Device uptime counter
- Free heap memory monitor
- Device status table

Access at: Grafana → Dashboards → IoT → IoT Sensor Dashboard

## Data Retention

InfluxDB is configured with a **30-day retention policy** by default. Data older than 30 days is automatically deleted.

To modify, change `DOCKER_INFLUXDB_INIT_RETENTION` in docker-compose.yml.

## SSL/TLS Configuration

### Development
Self-signed certificates work out of the box.

### Production
1. Place your certificates in `certs/`:
   - `fullchain.pem` - Certificate chain
   - `server.pem` - Server certificate
   - `server.key` - Private key

2. Configure Nginx reverse proxy for SSL termination (see nginx config examples).

## Service Health Checks

All services include Docker health checks:
- Services wait for dependencies to be healthy before starting
- Automatic restart on failure
- Health status visible via `docker compose ps`

## Maintenance

```bash
# View logs
docker compose logs -f [service-name]

# Restart a service
docker compose restart [service-name]

# Update images
docker compose pull && docker compose up -d

# Backup InfluxDB
docker compose exec influxdb influx backup /var/lib/influxdb2/backup

# Backup MongoDB (Graylog)
docker compose exec mongo mongodump --out /data/db/backup

# Stop everything
./stop.sh
```

## Testing MQTT

```bash
# Subscribe to all topics
./monitor-mqtt.sh

# Send test message
./test-mqtt.sh

# Manual test
mosquitto_pub -h localhost -p 42883 -u sensor -P "your-password" \
  -t "test/hello" -m '{"message": "hello"}'
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| MQTT connection refused | Check firewall, verify credentials in .env |
| Telegraf not receiving data | Verify MQTT credentials match .env |
| Graylog not starting | Wait for OpenSearch health check (can take 60s+) |
| No data in Grafana | Check InfluxDB connection, verify Telegraf logs |
| OpenSearch OOM | Increase `OPENSEARCH_JAVA_OPTS` memory |

### Check Service Health

```bash
# All services
docker compose ps

# Specific service logs
docker compose logs graylog
docker compose logs telegraf
```

## Security Notes

- Store credentials only in `.env` (gitignored)
- Use strong passwords (generated tokens recommended)
- Enable firewall rules for exposed ports
- Use SSL/TLS in production
- Regularly update Docker images

## File Structure

```
iot/
├── docker-compose.yml          # Service orchestration
├── .env.example                # Environment template
├── .env                        # Your credentials (gitignored)
├── start.sh                    # Start all services
├── stop.sh                     # Stop all services
├── test-mqtt.sh                # MQTT testing
├── monitor-mqtt.sh             # MQTT monitoring
├── certs/                      # SSL certificates
├── mosquitto/
│   └── conf/
│       ├── mosquitto.conf      # MQTT broker config
│       └── passwd              # MQTT user credentials
├── telegraf/
│   └── telegraf.conf           # Data pipeline config
└── grafana/
    └── provisioning/
        ├── dashboards/
        │   ├── dashboard.yml   # Dashboard provisioning
        │   └── iot-sensors.json # Pre-built dashboard
        └── datasources/
            └── influxdb.yml    # InfluxDB connection
```
