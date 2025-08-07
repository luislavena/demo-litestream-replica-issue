#!/bin/sh
set -eu -o pipefail

echo "Step 2: Starting replica containers (MinIO)..."

# Start replica containers using the replica profile
docker compose --profile replica up -d

# Wait for containers to be healthy
echo "Waiting for replica containers to be healthy..."
while true; do
  replica1_health=$(docker compose ps replica_1 --format "table {{.Name}}\t{{.Status}}" | tail -n1 | grep -o "healthy" || echo "not_healthy")
  replica2_health=$(docker compose ps replica_2 --format "table {{.Name}}\t{{.Status}}" | tail -n1 | grep -o "healthy" || echo "not_healthy")
  
  if [ "$replica1_health" = "healthy" ] && [ "$replica2_health" = "healthy" ]; then
    break
  fi
  
  echo "Waiting for replicas to be healthy..."
  sleep 5
done

echo "✓ Replica containers started with litestream bucket automatically created"