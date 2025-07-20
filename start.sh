#!/bin/bash
# IoT Stack Startup Script

echo "🚀 Starting IoT Monitoring Stack..."

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ .env file not found! Run setup first."
    exit 1
fi

# Check if certificates exist
if [ ! -f certs/server.key ] || [ ! -f certs/fullchain.pem ]; then
    echo "❌ SSL certificates not found in certs/ directory!"
    echo "   Generate self-signed: openssl req -new -x509 -days 365 -keyout certs/server.key -out certs/fullchain.pem -subj '/CN=localhost' -nodes"
    exit 1
fi

# Start services
echo "📦 Starting Docker services..."
docker compose up -d

echo "⏳ Waiting for services to start..."
sleep 10

echo "🔍 Service status:"
docker compose ps

echo ""
echo "🌐 Service URLs:"
echo "   Graylog:  http://$(hostname -I | awk '{print $1}'):9000"
echo "   Grafana:  http://$(hostname -I | awk '{print $1}'):3000"
echo "   MQTT:     $(hostname -I | awk '{print $1}'):8883 (TLS)"
echo ""
echo "🔑 Login credentials are in output.txt"
echo "📚 Full documentation in README.md"
echo ""
echo "✅ IoT Stack is starting up!"
