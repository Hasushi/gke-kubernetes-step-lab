#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

export TAG="v2"

./scripts/02-build-and-push.sh
./scripts/05-deploy.sh

source scripts/lib/env.sh

kubectl rollout history deployment/hello-k8s -n "${NAMESPACE}"
kubectl get pods -n "${NAMESPACE}" -o wide

echo "Updated to ${TAG}."
