#!/bin/bash

echo "Health monitor started..."

while true
do

    for FILE in envs/*.json
    do

        [ -e "$FILE" ] || continue

        ENV_ID=$(jq -r '.id' $FILE)

        STATUS=$(jq -r '.status' $FILE)

        # Skip already degraded environments
        if [ "$STATUS" = "degraded" ]; then
            continue
        fi

        mkdir -p logs/${ENV_ID}

        URL="http://localhost/${ENV_ID}/health"

        TIMESTAMP=$(date)

        START=$(date +%s%3N)

        HTTP_CODE=$(curl -s -o /dev/null \
            -w "%{http_code}" \
            $URL)

        END=$(date +%s%3N)

        LATENCY=$((END - START))

        echo "[$TIMESTAMP] status=$HTTP_CODE latency=${LATENCY}ms" \
            >> logs/${ENV_ID}/health.log

        if [ "$HTTP_CODE" != "200" ]; then

            FAILURES_FILE="logs/${ENV_ID}/failures.count"

            if [ ! -f "$FAILURES_FILE" ]; then

                echo 1 > $FAILURES_FILE

            else

                COUNT=$(cat $FAILURES_FILE)

                COUNT=$((COUNT + 1))

                echo $COUNT > $FAILURES_FILE

                if [ $COUNT -ge 3 ]; then

                    echo "WARNING: ${ENV_ID} marked degraded"

                    TMP_FILE=$(mktemp)

                    jq '.status = "degraded"' \
                        $FILE > $TMP_FILE

                    mv $TMP_FILE $FILE

                fi

            fi

        else

            rm -f logs/${ENV_ID}/failures.count

        fi

    done

    sleep 30

done
