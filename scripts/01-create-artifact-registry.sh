#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

if gcloud artifacts repositories describe "${AR_REPO}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" >/dev/null 2>&1; then
  echo "Artifact Registry repository already exists: ${AR_REPO}"
else
  gcloud artifacts repositories create "${AR_REPO}" \
    --repository-format=docker \
    --location="${REGION}" \
    --description="Docker images for GKE Kubernetes step lab" \
    --project="${PROJECT_ID}"
fi

gcloud auth configure-docker "${REGION}-docker.pkg.dev" --quiet

echo "Artifact Registry is ready."
