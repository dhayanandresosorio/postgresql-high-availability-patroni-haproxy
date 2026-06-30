#!/usr/bin/env bash

set -euo pipefail

echo "== Docker containers =="
docker compose ps

echo
echo "== Patroni cluster status from pg-1 =="
docker exec pg-1 patronictl -c /patroni.yml list || true

echo
echo "== Patroni cluster status from pg-2 =="
docker exec pg-2 patronictl -c /patroni.yml list || true
