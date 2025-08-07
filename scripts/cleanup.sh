#!/bin/sh
set -eu -o pipefail

echo "Cleaning up entire environment..."

# Stop all containers and remove volumes
docker compose down --volumes
docker compose --profile replica down --volumes
docker compose --profile app down --volumes

# Remove any remaining volumes
docker volume rm test-litestream-replica-issue_app_data 2>/dev/null || true
docker volume rm test-litestream-replica-issue_replica_1_data 2>/dev/null || true
docker volume rm test-litestream-replica-issue_replica_2_data 2>/dev/null || true

# Remove the built image
docker rmi litestream-app:latest 2>/dev/null || true

echo "✓ Environment cleaned up successfully"