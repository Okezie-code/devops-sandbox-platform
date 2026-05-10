#!/bin/bash

set -e

ENV_ID=$1

if [ -z "$ENV_ID" ]; then
    echo "Usage: ./destroy_env.sh <env_id>"
    exit 1
fi

STATE_FILE="envs/${ENV_ID}.json"

if [ ! -f "$STATE_FILE" ]; then
    echo "Environment not found"
    exit 1
fi

CONTAINER_ID=$(docker ps -aq \
    --filter "label=sandbox.env=${ENV_ID}")

NETWORK_NAME="${ENV_ID}-network"

echo "Destroying environment: $ENV_ID"

# Stop log shipping process
PID_FILE="logs/${ENV_ID}/logship.pid"

if [ -f "$PID_FILE" ]; then

    LOG_PID=$(cat $PID_FILE)

    kill $LOG_PID 2>/dev/null || true

fi

# Archive logs if they exist
mkdir -p logs/archived/${ENV_ID}

if [ -d "logs/${ENV_ID}" ]; then
    mv logs/${ENV_ID}/* logs/archived/${ENV_ID}/ 2>/dev/null || true
fi

# Stop and remove container
if [ ! -z "$CONTAINER_ID" ]; then
    docker stop $CONTAINER_ID || true
    docker rm $CONTAINER_ID || true
fi

# Remove isolated network
docker network rm $NETWORK_NAME || true

# Remove nginx config
rm -f nginx/conf.d/${ENV_ID}.conf

# Reload nginx
docker exec sandbox-nginx nginx -s reload

# Remove state file
rm -f $STATE_FILE

echo ""
echo "Environment Destroyed Successfully"
echo "----------------------------------"
echo "Environment ID: $ENV_ID"
