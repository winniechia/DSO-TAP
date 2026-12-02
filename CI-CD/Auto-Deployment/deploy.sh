#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT="kind-dso-tap-auto-test"
CLUSTER="dso-tap-auto-test"
NAMESPACE="dso-tap-auto-deploy"
ARTIFACT_DIR="${1:?Artifact directory is required}"
BUILD_ID="$(git rev-parse --short HEAD)"
IMAGE="dso-tap-auto-build:$BUILD_ID"
ARCHIVE="auto-build-$BUILD_ID.tar"

if [[ "$(kubectl config current-context)" != "$CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context."
    exit 1
fi

echo "Verifying build artifact..."
(cd "$ARTIFACT_DIR" && sha256sum -c "$ARCHIVE.sha256")

echo "Loading verified Docker image..."
docker load --input "$ARTIFACT_DIR/$ARCHIVE"
docker image inspect "$IMAGE" > /dev/null

kind load docker-image "$IMAGE" --name "$CLUSTER"

kubectl --context "$CONTEXT" create namespace "$NAMESPACE" \
    --dry-run=client -o yaml |
    kubectl --context "$CONTEXT" apply -f -

sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" \
    "$SCRIPT_DIR/deployment.yaml" |
    kubectl --context "$CONTEXT" apply -n "$NAMESPACE" -f -

kubectl --context "$CONTEXT" apply \
    -n "$NAMESPACE" -f "$SCRIPT_DIR/service.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/software-factory \
    -n "$NAMESPACE" --timeout=180s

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
