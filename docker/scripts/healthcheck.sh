#!/bin/sh
set -eu

cd /var/www/glpi

# Check HTTP availability
HTTP_CODE=$(curl -fsS \
    --max-time 5 \
    -o /dev/null \
    -w "%{http_code}" \
    http://127.0.0.1:8080/) || {
    echo "[HEALTH] ERROR: HTTP request failed."
    exit 1
}

if [ "$HTTP_CODE" != "200" ]; then
    echo "[HEALTH] ERROR: HTTP status $HTTP_CODE"
    exit 1
fi

# Check configuration
if [ ! -s config/config_db.php ] || [ ! -s config/glpicrypt.key ]; then
    echo "[HEALTH] ERROR: Configuration files missing."
    exit 1
fi

# Check database connectivity
if ! php -r '
mysqli_report(MYSQLI_REPORT_OFF);

$db = mysqli_init();
$db->options(MYSQLI_OPT_CONNECT_TIMEOUT, 3);
$db->options(MYSQLI_OPT_SSL_VERIFY_SERVER_CERT, true);
$db->ssl_set(null, null, getenv("DB_SSL_CA") ?: "/etc/ssl/certs/rds-ca-bundle.pem", null, null);

$connected = @$db->real_connect(
    getenv("DB_HOST"),
    getenv("DB_USER"),
    getenv("DB_PASSWORD"),
    getenv("DB_NAME"),
    (int)(getenv("DB_PORT") ?: 3306),
    null,
    MYSQLI_CLIENT_SSL
);

if (!$connected) {
    exit(1);
}

$result = $db->query("SELECT 1");

$db->close();

exit($result ? 0 : 1);
'; then
    echo "[HEALTH] ERROR: Secure database check failed."
    exit 1
fi

echo "[HEALTH] All checks passed."
exit 0
