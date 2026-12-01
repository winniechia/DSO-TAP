#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT="kind-dso-tap-auto"
NAMESPACE="dso-tap-auto-deploy"
IMAGE="${1:?Image digest is required}"

if [[ ! "$IMAGE" =~ ^ghcr\.io/winniechia/dso-tap-software-factory@sha256:[a-f0-9]{64}$ ]]; then
    echo "ERROR: A valid immutable image digest is required."
    exit 1
fi

if [[ "$(kubectl config current-context)" != "$CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

kubectl --context "$CONTEXT" create namespace "$NAMESPACE" \
    --dry-run=client -o yaml |
    kubectl --context "$CONTEXT" apply -f -

echo "Deploying verified image: $IMAGE"

sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" \
    "$SCRIPT_DIR/deployment.yaml" |
    kubectl --context "$CONTEXT" apply -n "$NAMESPACE" -f -

kubectl --context "$CONTEXT" apply \
    -n "$NAMESPACE" -f "$SCRIPT_DIR/service.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/software-factory \
    -n "$NAMESPACE" --timeout=180s

DEPLOYED_IMAGE="$(kubectl --context "$CONTEXT" \
    get deployment software-factory -n "$NAMESPACE" \
    -o jsonpath='{.spec.template.spec.containers[0].image}')"

if [[ "$DEPLOYED_IMAGE" != "$IMAGE" ]]; then
    echo "ERROR: Image digest mismatch."
    exit 1
fi

echo "Image digest verified."

kubectl --context "$CONTEXT" run "auto-smoke-$$" \
    -n "$NAMESPACE" \
    --image=curlimages/curl:8.12.1 \
    --restart=Never --rm -i \
    -- sh -ec '
        CODE=$(curl --fail --silent --show-error \
            --max-time 15 \
            -o /tmp/health.json \
            -w "%{http_code}" \
            http://software-factory/health)

        cat /tmp/health.json
        echo "HTTP Status: $CODE"

        test "$CODE" = "200"
        grep -Eq "\"status\"[[:space:]]*:[[:space:]]*\"healthy\"" \
            /tmp/health.json
    '

echo "Automatic deployment completed successfully."
