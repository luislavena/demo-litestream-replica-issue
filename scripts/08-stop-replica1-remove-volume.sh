#!/bin/sh
set -eu -o pipefail

echo "Step 8: Stopping replica_1 container and removing volume..."

# Stop and remove replica_1 container with its volume
docker compose rm -f --volumes replica_1

echo "✓ replica_1 container stopped and volume removed"