#!/bin/sh
set -eu -o pipefail

echo "Step 4: Starting app container with Litestream..."

# Start app container with Litestream in background
docker compose --profile app up -d

# Wait for app container to be running
echo "Waiting for app container to be running..."
while ! docker compose ps app --format "table {{.Name}}\t{{.Status}}" | tail -n1 | grep -q "Up"; do
  echo "Waiting for app container to start..."
  sleep 2
done

# Start Litestream replication in background
echo "Starting Litestream replication..."
docker exec -d litestream-app litestream replicate

echo "✓ App container started with Litestream replication running"