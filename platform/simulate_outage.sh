#!/bin/bash

set -e

ENV_ID=""
MODE=""

# Parse arguments
while [[ $# -gt 0 ]]
do

    case $1 in

        --env)
            ENV_ID="$2"
            shift 2
            ;;

        --mode)
            MODE="$2"
            shift 2
            ;;

        *)
            echo "Unknown argument: $1"
            exit 1
            ;;

    esac

done

if [ -z "$ENV_ID" ] || [ -z "$MODE" ]; then

    echo "Usage:"
    echo "./simulate_outage.sh --env ENV_ID --mode MODE"

    exit 1

fi

# Safety guard
if [[ "$ENV_ID" == *"nginx"* ]] || \
   [[ "$ENV_ID" == *"monitor"* ]] || \
   [[ "$ENV_ID" == *"daemon"* ]]; then

    echo "Refusing to simulate outage on protected service"

    exit 1

fi

CONTAINER_ID=$(docker ps -aq \
    --filter "label=sandbox.env=${ENV_ID}")

if [ -z "$CONTAINER_ID" ]; then

    echo "Environment container not found"

    exit 1

fi

NETWORK_NAME="${ENV_ID}-network"

case $MODE in

    crash)

        echo "Simulating crash outage..."

        docker kill $CONTAINER_ID
        ;;

    pause)

        echo "Simulating pause outage..."

        docker pause $CONTAINER_ID
        ;;

    network)

        echo "Simulating network outage..."

        docker network disconnect \
            sandbox-network \
            $CONTAINER_ID
        ;;

    recover)

        echo "Recovering environment..."

        docker start $CONTAINER_ID 2>/dev/null || true

        docker unpause $CONTAINER_ID 2>/dev/null || true

        docker network connect \
            sandbox-network \
            $CONTAINER_ID 2>/dev/null || true

        ;;

    *)

        echo "Invalid mode"

        exit 1
        ;;

esac

echo ""
echo "Outage simulation completed"
echo "Environment: $ENV_ID"
echo "Mode: $MODE"
