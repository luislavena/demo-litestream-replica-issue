#!/bin/sh
set -eu -o pipefail

echo "Step 10: Starting app container..."

# Start app container
docker compose --profile app up -d

# Wait for app container to be running
echo "Waiting for app container to be running..."
while ! docker compose ps app --format "table {{.Name}}\t{{.Status}}" | tail -n1 | grep -q "Up"; do
  echo "Waiting for app container to start..."
  sleep 2
done

# Restore from replicas using Litestream
echo "Attempting to restore database from replicas..."
docker exec litestream-app litestream restore -if-db-not-exists -if-replica-exists /data/test.db

echo "✓ App container started and restore attempted"