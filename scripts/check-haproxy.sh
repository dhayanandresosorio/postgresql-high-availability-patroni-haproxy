#!/usr/bin/env bash

set -euo pipefail

echo "== HAProxy container =="
docker compose ps haproxy

echo
echo "== HAProxy stats endpoint =="
curl -I http://localhost:7000 || true

echo
echo "== PostgreSQL port through HAProxy =="
nc -zv localhost 5432 || true
