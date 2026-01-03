#!/bin/bash
set -e

# Create .env file for the web panel from environment variables
cat > /etc/hysteria/core/scripts/webpanel/.env << EOF
PORT=${PORT:-28260}
DOMAIN=${DOMAIN:-localhost}
DEBUG=${DEBUG:-false}
ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
ADMIN_PASSWORD=${ADMIN_PASSWORD}
API_TOKEN=${API_TOKEN}
EXPIRATION_MINUTES=${EXPIRATION_MINUTES:-60}
ROOT_PATH=${ROOT_PATH:-panel}
DECOY_PATH=${DECOY_PATH:-}
EOF

# Update MongoDB connection to use container service name
MONGO_URI=${MONGO_URI:-mongodb://mongodb:27017/}
if [ -f /etc/hysteria/core/scripts/db/database.py ]; then
    sed -i "s|mongodb://localhost:27017/|${MONGO_URI}|g" /etc/hysteria/core/scripts/db/database.py
fi

# Wait for MongoDB to be ready
echo "Waiting for MongoDB to be ready..."
max_attempts=30
attempt=0
while [ $attempt -lt $max_attempts ]; do
    if python -c "from pymongo import MongoClient; MongoClient('${MONGO_URI}').server_info()" 2>/dev/null; then
        echo "MongoDB is ready!"
        break
    fi
    attempt=$((attempt + 1))
    echo "Attempt $attempt/$max_attempts - MongoDB not ready yet..."
    sleep 2
done

if [ $attempt -eq $max_attempts ]; then
    echo "Warning: Could not connect to MongoDB after $max_attempts attempts"
fi

# Start the web panel
cd /etc/hysteria/core/scripts/webpanel
exec python app.py
