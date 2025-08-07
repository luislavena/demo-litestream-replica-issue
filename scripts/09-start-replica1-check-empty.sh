#!/bin/sh
set -eu -o pipefail

echo "Step 9: Starting replica_1 and removing litestream bucket to simulate failure..."

# Start replica_1 container
docker compose up -d replica_1

# Wait for replica_1 to be healthy
echo "Waiting for replica_1 to be healthy..."
while ! docker compose ps replica_1 --format "table {{.Name}}\t{{.Status}}" | tail -n1 | grep -q "healthy"; do
  echo "Waiting for replica_1 to be healthy..."
  sleep 5
done

# Remove the litestream bucket entirely to simulate a failed/corrupted replica
echo "Removing litestream bucket from replica_1 to simulate complete failure..."
docker exec litestream-replica-1 sh -c "
  mc alias set local http://localhost:9000 minioadmin minioadmin > /dev/null 2>&1
  mc rb local/litestream --force 2>/dev/null || echo 'Bucket already removed or does not exist'
"

# Verify that replica_1 has no litestream bucket
echo "Verifying replica_1 has no litestream bucket..."
docker exec litestream-replica-1 sh -c "
  mc alias set local http://localhost:9000 minioadmin minioadmin > /dev/null 2>&1
  if mc ls local/ | grep -q 'litestream'; then
    echo '✗ replica_1 unexpectedly still has litestream bucket'
    exit 1
  else
    echo '✓ replica_1 has no litestream bucket (simulating complete failure)'
  fi
"

echo "✓ replica_1 restarted with bucket completely removed to simulate failure"