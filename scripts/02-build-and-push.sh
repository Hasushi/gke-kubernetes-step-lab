#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

docker build \
  --build-arg APP_VERSION="${TAG}" \
  -t "${IMAGE_URI}" .

docker push "${IMAGE_URI}"

echo "Pushed image: ${IMAGE_URI}"
