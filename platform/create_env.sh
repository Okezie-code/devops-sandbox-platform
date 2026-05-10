#!/bin/bash

set -e

NAME=$1
TTL_MINUTES=${2:-30}

if [ -z "$NAME" ]; then
    echo "Usage: ./create_env.sh <name> [ttl_minutes]"
    exit 1
fi

ENV_ID="env-$(openssl rand -hex 3)"

NETWORK_NAME="${ENV_ID}-network"

CONTAINER_NAME="${ENV_ID}-container"

CREATED_AT=$(date +%s)

TTL_SECONDS=$((TTL_MINUTES * 60))

echo "Creating environment: $ENV_ID"

# Create isolated network

# Start sandbox container
docker run -d \
    --name $CONTAINER_NAME \
    --network devops-sandbox_sandbox-network \
    --label sandbox.env=$ENV_ID \
    sandbox-demo-app

# Generate nginx config
cat > nginx/conf.d/${ENV_ID}.conf <<EOF
server {
    listen 80;

    location /${ENV_ID}/ {

        proxy_pass http://${CONTAINER_NAME}:5000/;

        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
EOF

# Connect container to shared nginx network
docker network connect sandbox-network $CONTAINER_NAME

# Reload nginx
docker exec sandbox-nginx nginx -s reload

# Create log directory
mkdir -p logs/${ENV_ID}

# Start log shipping
docker logs -f $CONTAINER_NAME \
    >> logs/${ENV_ID}/app.log 2>&1 &

LOG_PID=$!

echo $LOG_PID > logs/${ENV_ID}/logship.pid

# Create state file safely
TMP_FILE=$(mktemp)

cat > $TMP_FILE <<EOF
{
  "id": "$ENV_ID",
  "name": "$NAME",
  "created_at": $CREATED_AT,
  "ttl": $TTL_SECONDS,
  "status": "active"
}
EOF

mv $TMP_FILE envs/${ENV_ID}.json

echo ""
echo "Environment Created Successfully"
echo "--------------------------------"
echo "Environment ID: $ENV_ID"
echo "Name: $NAME"
echo "TTL: $TTL_MINUTES minutes"
echo ""
echo "URL:"
echo "http://$(curl -s ifconfig.me)/${ENV_ID}/"
