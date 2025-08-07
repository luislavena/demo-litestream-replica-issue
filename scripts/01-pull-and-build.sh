#!/bin/sh
set -eu -o pipefail

echo "Step 1: Pulling container images and building local image..."

# Pull images and build using docker compose
echo "Pulling and building images with docker compose..."
docker compose pull
docker compose build

echo "✓ Images pulled and built successfully"