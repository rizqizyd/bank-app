#!/bin/sh

set -e

if [ -z "${DB_SOURCE:-}" ]; then
    echo "DB_SOURCE is required; pass it through the container environment or --env-file" >&2
    exit 1
fi

echo "run db migration"
/app/migrate -path /app/migration -database "$DB_SOURCE" -verbose up

echo "start the app"
exec "$@"

