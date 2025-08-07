#!/bin/sh
set -eu -o pipefail

echo "Step 7: Stopping app container and removing volume..."

# Stop app container and remove its volume
docker compose --profile app down --volumes

echo "✓ App container stopped and volume removed"