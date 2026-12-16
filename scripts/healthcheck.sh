#!/usr/bin/env bash
set -euo pipefail

TARGET_URL="${1:-http://localhost:8080}"

echo "Checking application: $TARGET_URL"

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed."
    exit 1
fi

HTTP_STATUS=$(curl -sS -o /dev/null -w "%{http_code}" \
    --max-time 10 "$TARGET_URL") || {
    echo "ERROR: Application is unreachable."
    exit 1
}

if [ "$HTTP_STATUS" = "200" ]; then
    echo "SUCCESS: Application returned HTTP 200."
    exit 0
else
    echo "ERROR: Expected HTTP 200 but received $HTTP_STATUS."
    exit 1
fi
