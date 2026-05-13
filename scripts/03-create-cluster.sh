#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

if gcloud container clusters describe "${CLUSTER_NAME}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" >/dev/null 2>&1; then
  echo "GKE cluster already exists: ${CLUSTER_NAME}"
else
  gcloud container clusters create-auto "${CLUSTER_NAME}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}"
fi

echo "Cluster is ready."
