#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

PREFIX=dzhabrailov-11
IMAGE="$PREFIX/probe:2.0"

for NAME in "$PREFIX-web" "$PREFIX-db"; do
  if docker container inspect "$NAME" >/dev/null 2>&1; then
    docker stop "$NAME"
    docker rm "$NAME"
  fi
done

docker build --build-arg VERSION=2.0 -t "$IMAGE" .

docker volume create "$PREFIX-data"

docker run -d \
  --name "$PREFIX-db" \
  -e POSTGRES_PASSWORD=lab \
  -e POSTGRES_DB=lab \
  -p 8035:5432 \
  -v "$PREFIX-data:/var/lib/postgresql/data" \
  postgres:16-alpine

docker run -d \
  --name "$PREFIX-web" \
  --add-host host.docker.internal:host-gateway \
  -e APP_PORT=5011 \
  -e MARKER=datalab \
  -e DATABASE_URL=postgresql://postgres:lab@host.docker.internal:8035/lab \
  -p 8033:5011 \
  "$IMAGE"

SECONDS=0

until curl -sf -m 3 http://localhost:8033/notes > /dev/null; do
  if [ "$SECONDS" -ge 60 ]; then
    echo "База или приложение не готовы"
    exit 1
  fi
  sleep 2
done

curl -fsS http://localhost:8033/notes | python3 -m json.tool --no-ensure-ascii
