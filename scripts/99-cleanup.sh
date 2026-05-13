#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

echo "This will delete:"
echo "- Kubernetes namespace: ${NAMESPACE}"
echo "- GKE cluster: ${CLUSTER_NAME}"
echo
read -r -p "Continue? [y/N] " answer

if [[ "${answer}" != "y" && "${answer}" != "Y" ]]; then
  echo "Canceled."
  exit 0
fi

kubectl delete namespace "${NAMESPACE}" --ignore-not-found=true || true

gcloud container clusters delete "${CLUSTER_NAME}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --quiet

echo
read -r -p "Also delete Artifact Registry repository ${AR_REPO}? [y/N] " answer_ar

if [[ "${answer_ar}" == "y" || "${answer_ar}" == "Y" ]]; then
  gcloud artifacts repositories delete "${AR_REPO}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}" \
    --quiet
fi

echo "Cleanup done."
