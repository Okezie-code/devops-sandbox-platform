#!/bin/bash

LOG_FILE="logs/cleanup.log"

echo "Cleanup daemon started..."

while true
do

    for FILE in envs/*.json
    do

        # Skip if no files exist
        [ -e "$FILE" ] || continue

        ENV_ID=$(jq -r '.id' $FILE)

        CREATED_AT=$(jq -r '.created_at' $FILE)

        TTL=$(jq -r '.ttl' $FILE)

        NOW=$(date +%s)

        EXPIRES_AT=$((CREATED_AT + TTL))

        if [ $NOW -gt $EXPIRES_AT ]; then

            TIMESTAMP=$(date)

            echo "[$TIMESTAMP] Expired environment detected: $ENV_ID" \
                | tee -a $LOG_FILE

            ./platform/destroy_env.sh $ENV_ID \
                | tee -a $LOG_FILE

        fi

    done

    sleep 60

done
