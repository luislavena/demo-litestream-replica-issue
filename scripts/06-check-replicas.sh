#!/bin/sh
set -eu -o pipefail

echo "Step 6: Checking that both replicas have the data..."

# Wait for replication to sync
echo "Waiting for replication to complete..."
sleep 5

# Check replica_1 has data
echo "Checking replica_1 for data..."
docker exec litestream-replica-1 sh -c "
  mc alias set local http://localhost:9000 minioadmin minioadmin > /dev/null 2>&1
  if mc ls local/litestream/ | grep -q '.'; then
    echo '✓ replica_1 has data in litestream bucket'
    mc ls local/litestream/
  else
    echo '✗ replica_1 has no data in litestream bucket'
    exit 1
  fi
"

# Check replica_2 has data
echo "Checking replica_2 for data..."
docker exec litestream-replica-2 sh -c "
  mc alias set local http://localhost:9000 minioadmin minioadmin > /dev/null 2>&1
  if mc ls local/litestream/ | grep -q '.'; then
    echo '✓ replica_2 has data in litestream bucket'
    mc ls local/litestream/
  else
    echo '✗ replica_2 has no data in litestream bucket'
    exit 1
  fi
"

echo "✓ Both replicas contain the replicated data"