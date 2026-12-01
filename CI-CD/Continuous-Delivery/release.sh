#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT="kind-dso-tap"
STAGING="dso-tap-cd-staging"
PRODUCTION="dso-tap-cd-production"

if [[ "$(kubectl config current-context)" != "$CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

echo "Checking staging deployment..."
kubectl --context "$CONTEXT" rollout status \
    deployment/software-factory \
    -n "$STAGING" --timeout=120s

echo "Running staging smoke test..."
kubectl --context "$CONTEXT" run "release-check-$$" \
    -n "$STAGING" \
    --image=curlimages/curl:8.12.1 \
    --restart=Never --rm -i \
    -- curl --fail --silent --show-error \
    --max-time 15 http://software-factory/health

echo
echo "MANUAL RELEASE GATE"
read -r -p "Type APPROVE to release to production: " APPROVAL

if [[ "$APPROVAL" != "APPROVE" ]]; then
    echo "Release cancelled. Production unchanged."
    exit 1
fi

echo "Deploying approved release..."
kubectl --context "$CONTEXT" apply \
    -n "$PRODUCTION" \
    -f "$SCRIPT_DIR/deployment.yaml" \
    -f "$SCRIPT_DIR/service.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/software-factory \
    -n "$PRODUCTION" --timeout=120s

echo "Production rollout completed."
