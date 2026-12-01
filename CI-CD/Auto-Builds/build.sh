#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SOURCE_DIR="$REPO_ROOT/CI-CD/Software-Factory"
BUILD_ID="$(git rev-parse --short HEAD)"
IMAGE="dso-tap-auto-build:$BUILD_ID"
OUTPUT_DIR="${BUILD_OUTPUT_DIR:-/tmp/dso-tap-auto-builds}"

mkdir -p "$OUTPUT_DIR"

echo "Starting automated build: $BUILD_ID"

docker build \
  --tag "$IMAGE" \
  "$SOURCE_DIR"

docker save "$IMAGE" \
  --output "$OUTPUT_DIR/auto-build-$BUILD_ID.tar"

(cd "$OUTPUT_DIR" && sha256sum "auto-build-$BUILD_ID.tar" > "auto-build-$BUILD_ID.tar.sha256")

echo "Build completed successfully."
echo "Image: $IMAGE"
echo "Artifacts: $OUTPUT_DIR"
