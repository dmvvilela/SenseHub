# IoT Monitoring Stack

Complete dockerized IoT monitoring solution with TLS-secured MQTT, log aggregation, and visualization.

## Architecture

- **Mosquitto**: TLS-secured MQTT broker (port 42883)
- **Telegraf**: Converts MQTT JSON to GELF format
- **Graylog**: Log storage and search (port 9000)
- **InfluxDB**: Time-series database
- **Grafana**: Dashboards and visualization (port 3000)
- **MongoDB + Elasticsearch**: Graylog dependencies

## Quick Start

1. **Start the stack**:
   ```bash
   docker-compose up -d
   ```

2. **Check status**:
   ```bash
   docker-compose ps
   docker-compose logs -f graylog
   ```

3. **Access services**:
   - Graylog: http://your-server:9000 (admin/check-output.txt)
   - Grafana: http://your-server:3000 (admin/check-output.txt)

## ESP32 Configuration

Connect your ESP32 devices to MQTT broker:

- **Host**: your-server-ip
- **Port**: 42883 (TLS)
- **Username**: sensor
- **Password**: (check output.txt)
- **Topics**: 
  - `sensors/{device_id}/data` - sensor data
  - `sensors/{device_id}/status` - device status
  - `esp32/{device_id}/telemetry` - system telemetry

### Sample JSON payload:
```json
{
  "timestamp": "2024-01-15T10:30:00Z",
  "temperature": 23.5,
  "humidity": 45.2,
  "pressure": 1013.25,
  "device_id": "esp32_01",
  "rssi": -67,
  "uptime": 3600,
  "short_message": "Sensor reading",
  "level": 1
}
```

## SSL Certificates

**Development**: Self-signed certificates are generated automatically.

**Production**: Replace certificates in `certs/` directory:
- `fullchain.pem` - Certificate chain
- `server.pem` - Server certificate  
- `server.key` - Private key

### Using Let's Encrypt with Caddy:
```bash
# Install Caddy
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt update && sudo apt install caddy

# Create Caddyfile
echo "your-domain.com {
  reverse_proxy localhost:9000
  tls {
    on_demand
  }
}" > Caddyfile

# Copy certificates to certs/
sudo cp /var/lib/caddy/.local/share/caddy/certificates/acme-v02.api.letsencrypt.org-directory/your-domain.com/your-domain.com.crt certs/fullchain.pem
sudo cp /var/lib/caddy/.local/share/caddy/certificates/acme-v02.api.letsencrypt.org-directory/your-domain.com/your-domain.com.key certs/server.key
```

## Graylog Configuration

1. **Create GELF Input**:
   - Go to System → Inputs
   - Launch new GELF UDP input on port 12201
   - Set node to "All nodes"

2. **Create Index**:
   - Go to System → Indices
   - Create rotation/retention policies as needed

## Grafana Setup

1. **Login**: admin / (check output.txt)
2. **InfluxDB datasource** is pre-configured
3. **Import dashboards** for IoT visualization

## Maintenance

```bash
# View logs
docker-compose logs -f [service-name]

# Restart service
docker-compose restart [service-name]

# Update images
docker-compose pull && docker-compose up -d

# Backup data
docker-compose exec mongo mongodump --out /data/db/backup
docker-compose exec influxdb influx backup /var/lib/influxdb2/backup

# Reset passwords
source .env && echo $GRAYLOG_ROOT_PASSWORD
```

## Troubleshooting

- **MQTT connection issues**: Check certificates and firewall
- **Telegraf not receiving**: Check MQTT credentials and topics
- **Graylog not starting**: Check MongoDB and Elasticsearch health
- **No data in Grafana**: Verify InfluxDB connection and Telegraf output

## Security Notes

- Change default passwords (stored in output.txt)
- Use proper SSL certificates in production
- Configure firewall rules
- Enable authentication for all services
- Regular security updates

## File Structure

```
/opt/iot/
├── docker-compose.yml           # Main orchestration
├── .env                        # Environment variables
├── output.txt                  # Generated passwords
├── README.md                   # This file
├── certs/                      # SSL certificates
├── mosquitto/conf/             # MQTT broker config
├── telegraf/                   # Telegraf configuration
└── grafana/provisioning/       # Grafana auto-config
```

## Current Status - Known Issues

**⚠️ Graylog is currently not accessible** due to Elasticsearch/OpenSearch compatibility issues on this server.

**✅ Working Services:**
- **MQTT Broker**: 65.109.89.213:42883 (Ready for ESP32 connections)
- **Telegraf**: Converting MQTT → InfluxDB (Working)
- **InfluxDB**: http://65.109.89.213:42086 (Time-series database - Working)
- **Grafana**: http://65.109.89.213:42001 (Dashboards - Working)

**🔧 Graylog Troubleshooting:**
The issue is with Elasticsearch/OpenSearch not starting properly on this server configuration. 
This is likely due to memory mapping or security policies.

**🚀 You can still use the IoT stack for:**
1. MQTT data collection from ESP32 devices
2. Time-series data storage in InfluxDB
3. Real-time dashboards in Grafana
4. Data visualization and monitoring

**📊 Alternative Logging:**
- Telegraf logs all MQTT messages to stdout (viewable with `docker compose logs telegraf`)
- InfluxDB stores all time-series data for analysis

## SSL-Secured Web Access

Your IoT services are now available with SSL certificates:

🔒 **Secure Web Interfaces:**
- **Grafana**: https://grafana.iot.ok-it.org
- **InfluxDB**: https://influxdb.iot.ok-it.org  
- **Graylog**: https://graylog.iot.ok-it.org

📡 **MQTT Access** (Direct TCP connection):
- Host: 65.109.89.213
- Port: 42883 (Plain MQTT)

## SSL Certificate Details

- **Provider**: Let's Encrypt
- **Auto-renewal**: Enabled via Certbot
- **Proxy**: Nginx reverse proxy with SSL termination
- **Security**: HTTPS redirect enabled (HTTP automatically redirects to HTTPS)

## Domain Configuration

All web services are proxied through Nginx:
- Nginx receives HTTPS traffic on port 443
- SSL termination handled by Nginx
- Traffic forwarded to local Docker services
- WebSocket support enabled for Grafana

