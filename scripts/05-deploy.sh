#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

cp -R k8s/base/. "${TMP_DIR}/"

python3 - "$TMP_DIR" "$IMAGE_URI" "$NAMESPACE" <<'PY'
import pathlib
import sys

root = pathlib.Path(sys.argv[1])
image_uri = sys.argv[2]
namespace = sys.argv[3]

for path in root.glob("*.yaml"):
    text = path.read_text()
    text = text.replace("IMAGE_PLACEHOLDER", image_uri)
    text = text.replace("NAMESPACE_PLACEHOLDER", namespace)
    path.write_text(text)
PY

kubectl apply -f "${TMP_DIR}"

kubectl rollout status deployment/hello-k8s -n "${NAMESPACE}"

echo "Deployed ${IMAGE_URI} to namespace ${NAMESPACE}."
