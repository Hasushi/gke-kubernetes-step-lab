#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

cp -R k8s/optional/. "${TMP_DIR}/"

python3 - "$TMP_DIR" "$NAMESPACE" <<'PY'
import pathlib
import sys

root = pathlib.Path(sys.argv[1])
namespace = sys.argv[2]

for path in root.glob("*.yaml"):
    text = path.read_text()
    text = text.replace("NAMESPACE_PLACEHOLDER", namespace)
    path.write_text(text)
PY

kubectl apply -f "${TMP_DIR}"
kubectl get hpa -n "${NAMESPACE}"
