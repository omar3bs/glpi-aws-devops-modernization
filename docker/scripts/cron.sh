#!/bin/sh
set -eu

cd /var/www/glpi

CRON_INTERVAL="${CRON_INTERVAL:-60}"

echo "[CRON] GLPI scheduler starting..."
echo "[CRON] Execution interval: ${CRON_INTERVAL} seconds"

while true; do
    echo "[CRON] $(date -u) - Running automatic actions..."

    if php front/cron.php; then
        echo "[CRON] Execution completed successfully."
    else
        echo "[CRON] ERROR: Automatic action runner failed." >&2
    fi

    sleep "$CRON_INTERVAL"
done
