#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE=/etc/apache2/sites-available/000-default.conf

SERVER_NAME=${SERVER_NAME:-localhost}
SERVER_NAME_ID_SERVICE=${SERVER_NAME_ID_SERVICE:-localhost}

# Set server name so it's not determined from the Host header (which can lead to various host header attacks)
echo "Server name: $SERVER_NAME"
sed -ri -e "s/\{\{SERVER_NAME\}\}/${SERVER_NAME}/" $CONFIG_FILE

# Set server name so it's not determined from the Host header (which can lead to various host header attacks)
echo "Server name id service: $SERVER_NAME_ID_SERVICE"
sed -ri -e "s/\{\{SERVER_NAME_ID_SERVICE\}\}/${SERVER_NAME_ID_SERVICE}/g" $CONFIG_FILE

if [[ ! -z "${SERVER_ADMIN+x}" ]]; then
    # Set server name so it's not determined from the Host header (which can lead to various host header attacks)
    echo "Server admin: $SERVER_ADMIN"
    sed -ri -e "s/^(\s*)#? ?ServerAdmin .*/\1ServerAdmin ${SERVER_ADMIN}/g" $CONFIG_FILE
fi

echo Starting server
exec docker-php-entrypoint "$@"
