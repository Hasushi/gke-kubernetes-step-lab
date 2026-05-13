#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/lib/env.sh

kubectl get deployment,pods,svc -n "${NAMESPACE}"
echo

echo "Recent events:"
kubectl get events -n "${NAMESPACE}" --sort-by=.lastTimestamp | tail -20
echo

echo "Waiting for external IP..."
for i in $(seq 1 60); do
  EXTERNAL_IP="$(kubectl get svc hello-k8s -n "${NAMESPACE}" -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
  if [[ -n "${EXTERNAL_IP}" ]]; then
    echo "External IP: ${EXTERNAL_IP}"
    echo "Try:"
    echo "curl http://${EXTERNAL_IP}/"
    echo "curl http://${EXTERNAL_IP}/version"
    exit 0
  fi
  sleep 5
done

echo "External IP is still pending. Run this later:"
echo "kubectl get svc hello-k8s -n ${NAMESPACE}"
