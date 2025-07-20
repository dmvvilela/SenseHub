#!/bin/bash
# IoT Stack Stop Script

echo "🛑 Stopping IoT Monitoring Stack..."
docker compose down

echo "✅ All services stopped"
