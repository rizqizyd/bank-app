#!/bin/sh

set -e

if [ -z "${DB_SOURCE:-}" ]; then
    echo "DB_SOURCE is required; pass it through the container environment or --env-file" >&2
    exit 1
fi

echo "run db migration"
MIGRATION_DB_SOURCE="$DB_SOURCE"
case "$MIGRATION_DB_SOURCE" in
    postgresql://*) MIGRATION_DB_SOURCE="postgres://${MIGRATION_DB_SOURCE#postgresql://}" ;;
esac
/app/migrate -path /app/migration -database "$MIGRATION_DB_SOURCE" -verbose up

echo "start the app"
exec "$@"

