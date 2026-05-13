#!/usr/bin/env bash
set -euo pipefail

if [[ -f ".env" ]]; then
  # shellcheck disable=SC1091
  source ".env"
fi

: "${PROJECT_ID:?PROJECT_ID is required. Copy env.example to .env and edit it.}"

REGION="${REGION:-asia-northeast1}"
CLUSTER_NAME="${CLUSTER_NAME:-gke-step-lab}"
AR_REPO="${AR_REPO:-gke-lab}"
IMAGE_NAME="${IMAGE_NAME:-hello-k8s}"
NAMESPACE="${NAMESPACE:-gke-step-lab}"
TAG="${TAG:-v1}"

IMAGE_URI="${REGION}-docker.pkg.dev/${PROJECT_ID}/${AR_REPO}/${IMAGE_NAME}:${TAG}"

echo "PROJECT_ID=${PROJECT_ID}"
echo "REGION=${REGION}"
echo "CLUSTER_NAME=${CLUSTER_NAME}"
echo "AR_REPO=${AR_REPO}"
echo "IMAGE_NAME=${IMAGE_NAME}"
echo "NAMESPACE=${NAMESPACE}"
echo "TAG=${TAG}"
echo "IMAGE_URI=${IMAGE_URI}"
