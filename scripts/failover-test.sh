#!/usr/bin/env bash

set -euo pipefail

echo "== Current cluster status =="
docker exec pg-1 patronictl -c /patroni.yml list || docker exec pg-2 patronictl -c /patroni.yml list || true

echo
echo "== Stopping pg-1 to test failover =="
docker stop pg-1

echo
echo "== Waiting for failover =="
sleep 10

echo
echo "== Cluster status after stopping pg-1 =="
docker exec pg-2 patronictl -c /patroni.yml list || true

echo
echo "== Starting pg-1 again =="
docker start pg-1

echo
echo "== Waiting for recovery =="
sleep 10

echo
echo "== Final cluster status =="
docker exec pg-2 patronictl -c /patroni.yml list || true
