# Understand Service Mesh

**DSO-TAP | Modern Application Designs | Hands-on lab: November 29, 2026**

## Objective

Demonstrate service-to-service connectivity, proxy injection, traffic routing, mutual TLS policy enforcement, and safe infrastructure cleanup using Istio on a local Kubernetes cluster.

## Third-Grade Analogy — A School Communication System

Imagine a school with many classrooms. Teachers concentrate on teaching while communication assistants deliver messages, check identities, seal messages, and follow routing rules set by the principal. The hallways already connect the classrooms; the assistants add communication management and security. The principal sets rules but does not personally deliver every message. This describes the sidecar model used in this lab, not every service mesh architecture.

| School analogy | Technical term |
|---|---|
| School | Kubernetes cluster |
| Classroom | Microservice |
| Hallway | Kubernetes networking |
| Communication management system | Service mesh |
| Principal setting rules | Control plane |
| Principal's office | Istiod |
| Assistants delivering messages | Data plane |
| Classroom communication assistant | Envoy sidecar |
| Automatically assigning assistants | Sidecar injection |
| Classroom versions | Service subsets |
| Classroom version directory | DestinationRule |
| Message routing instructions | VirtualService |
| Both parties checking identity and sealing messages | mTLS |
| Only authenticated encrypted messages accepted | STRICT |
| Encrypted or ordinary messages accepted | PERMISSIVE |
| Communication records | Observability |
| Rule form template | CRD |

## Environment and design decisions

Windows Docker Desktop, Ubuntu WSL2, kind cluster dso-tap, context kind-dso-tap, Kubernetes v1.32.2, one Ready control-plane node. Node capacity: 24 CPU, 15883960 Ki memory; baseline requests 950m CPU and 290 Mi memory (reservations, not live usage). Five existing namespaces, zero CRDs and zero Helm releases. Existing Nginx deployment retained.

Istio sidecar mode and official Bookinfo were selected for a short-lived local lab. Helm chart metadata did not specify Kubernetes compatibility. The rendered official support matrix listed Kubernetes 1.32 as supported by Istio 1.30 and 1.31; the local chart search returned 1.30.8 but no 1.31 versions. The reason for that discrepancy was not established. Version 1.30.8 was pinned for reproducibility; it was near its listed December 16, 2026 EOL and is not a production recommendation. No AWS resources were created.

## Steps taken and commands

### 1. Baseline and compatibility

```bash
kubectl get nodes
kubectl config current-context
kubectl describe node dso-tap-control-plane
helm list --all-namespaces --all
kubectl get crd
kubectl get namespaces
helm repo add istio https://istio-release.storage.googleapis.com/charts
helm repo update
helm search repo istio/istiod --versions | head -20
helm show chart istio/istiod --version 1.30.8
curl -fsSL https://raw.githubusercontent.com/istio/istio.io/master/content/en/docs/releases/supported-releases/index.md
curl -fsSL https://istio.io/latest/docs/releases/supported-releases/ | sed 's/<[^>]*>/ /g' | grep -i -A 15 'Supported Kubernetes'
helm search repo istio/istiod --versions | grep -E '[[:space:]]1\.31\.'
helm show chart istio/base --version 1.30.8
```

The raw documentation contained a generated table placeholder, so the rendered page was consulted. The chart search for 1.31 returned no output.

### 2. Install control plane

```bash
kubectl --context kind-dso-tap create namespace istio-system
helm install istio-base istio/base --version 1.30.8 --namespace istio-system --kube-context kind-dso-tap --set defaultRevision=default --wait --timeout 5m
kubectl --context kind-dso-tap get crd
helm install istiod istio/istiod --version 1.30.8 --namespace istio-system --kube-context kind-dso-tap --wait --timeout 5m
kubectl --context kind-dso-tap get pods -n istio-system -o wide
```

Both releases deployed at revision 1. Base installed 15 CRDs. Istiod pod istiod-668895bfbc-mntgs was 1/1 Running, zero restarts. Istiod distributes configuration; Envoy proxies handle application traffic.

### 3. Deploy and verify data plane

```bash
kubectl --context kind-dso-tap create namespace dso-tap-mesh
kubectl --context kind-dso-tap label namespace dso-tap-mesh istio-injection=enabled
kubectl --context kind-dso-tap apply -n dso-tap-mesh -f https://raw.githubusercontent.com/istio/istio/1.30.8/samples/bookinfo/platform/kube/bookinfo.yaml
kubectl --context kind-dso-tap get pods -n dso-tap-mesh -o wide
kubectl --context kind-dso-tap wait --for=condition=Ready pod --all -n dso-tap-mesh --timeout=300s
kubectl --context kind-dso-tap get pods -n dso-tap-mesh -o custom-columns='POD:.metadata.name,CONTAINERS:.spec.containers[*].name'
kubectl --context kind-dso-tap exec -n dso-tap-mesh deployment/ratings-v1 -c ratings -- curl -sS -o /dev/null -w 'HTTP Status: %{http_code}\n' http://productpage:9080/productpage
```

Four services, four service accounts and six deployments were created. All six pods became Ready and contained the application container plus istio-proxy: details-v1, productpage-v1, ratings-v1, reviews-v1, reviews-v2, reviews-v3. Internal request returned HTTP 200. No ingress gateway was installed.

### 4. Traffic routing

Run the following command before and after applying routing rules:

```bash
kubectl --context kind-dso-tap exec -n dso-tap-mesh deployment/ratings-v1 -c ratings -- sh -c 'for i in $(seq 1 12); do curl -fsS http://reviews:9080/reviews/0; echo; done'
```

Define subsets using DestinationRule:

```bash
kubectl --context kind-dso-tap apply -n dso-tap-mesh -f - <<'EOF'
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: reviews
spec:
  host: reviews
  subsets:
  - name: v1
    labels:
      version: v1
  - name: v2
    labels:
      version: v2
  - name: v3
    labels:
      version: v3
EOF
```

Route all requests to v1 using VirtualService:

```bash
kubectl --context kind-dso-tap apply -n dso-tap-mesh -f - <<'EOF'
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: reviews
spec:
  hosts:
  - reviews
  http:
  - route:
    - destination:
        host: reviews
        subset: v1
      weight: 100
EOF
```

| Version | Before | After |
|---|---:|---:|
| v1 | 3/12 (25%) | 12/12 (100%) |
| v2 | 5/12 (41.7%) | 0/12 |
| v3 | 4/12 (33.3%) | 0/12 |

All twelve post-policy responses came from reviews-v1-5695cbbdd8-jlvsj. No application code changes or redeployment were needed. This was a small functional sample, not a statistical load-balancing or performance test.

### 5. Security: STRICT mTLS and A-B-A control test

```bash
kubectl --context kind-dso-tap apply -n dso-tap-mesh -f - <<'EOF'
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
spec:
  mtls:
    mode: STRICT
EOF
kubectl --context kind-dso-tap exec -n dso-tap-mesh deployment/ratings-v1 -c ratings -- curl -sS -o /dev/null -w 'HTTP Status: %{http_code}\n' http://productpage:9080/productpage
kubectl --context kind-dso-tap run mesh-test-client -n dso-tap-mesh --image=curlimages/curl:8.12.1 --restart=Never --annotations="sidecar.istio.io/inject=false" --command -- sleep 3600
kubectl --context kind-dso-tap get pod mesh-test-client -n dso-tap-mesh -o custom-columns='POD:.metadata.name,STATUS:.status.phase,CONTAINERS:.spec.containers[*].name,READY:.status.containerStatuses[*].ready'
kubectl --context kind-dso-tap exec -n dso-tap-mesh mesh-test-client -- curl -v --connect-timeout 5 --max-time 10 http://productpage:9080/productpage
kubectl --context kind-dso-tap patch peerauthentication default -n dso-tap-mesh --type=merge -p '{"spec":{"mtls":{"mode":"PERMISSIVE"}}}'
kubectl --context kind-dso-tap exec -n dso-tap-mesh mesh-test-client -- curl -sS --connect-timeout 5 --max-time 10 -o /dev/null -w 'HTTP Status: %{http_code}\n' http://productpage:9080/productpage
kubectl --context kind-dso-tap patch peerauthentication default -n dso-tap-mesh --type=merge -p '{"spec":{"mtls":{"mode":"STRICT"}}}'
kubectl --context kind-dso-tap exec -n dso-tap-mesh mesh-test-client -- curl -sS --connect-timeout 5 --max-time 10 -o /dev/null -w 'HTTP Status: %{http_code}\n' http://productpage:9080/productpage
```

| Client | Policy | Observed result |
|---|---|---|
| ratings-v1 with proxy | STRICT | HTTP 200 |
| mesh-test-client without proxy | STRICT | DNS resolved, TCP connected, connection reset, curl exit 56 |
| Same non-mesh client | PERMISSIVE | HTTP 200 |
| Same non-mesh client | STRICT restored | HTTP 000, connection reset, exit 56 |

The test pod was Running with exactly one ready container. The A-B-A experiment isolates the policy as the likely cause of rejection. HTTP 000 is curl's indication that no HTTP response was received, not an HTTP status returned by the server. Applications can use HTTP while proxies negotiate mTLS. Certificates and encrypted packets were not directly inspected. mTLS authenticates peers; fine-grained authorization is a separate concern.

### 6. Cleanup and baseline restoration

```bash
kubectl --context kind-dso-tap delete namespace dso-tap-mesh --wait=true --timeout=300s
helm uninstall istiod --namespace istio-system --kube-context kind-dso-tap --wait --timeout 5m
helm uninstall istio-base --namespace istio-system --kube-context kind-dso-tap --wait --timeout 5m
kubectl --context kind-dso-tap get crd
kubectl --context kind-dso-tap delete crd \
  authorizationpolicies.security.istio.io \
  destinationrules.networking.istio.io \
  envoyfilters.networking.istio.io \
  gateways.networking.istio.io \
  peerauthentications.security.istio.io \
  proxyconfigs.networking.istio.io \
  requestauthentications.security.istio.io \
  serviceentries.networking.istio.io \
  sidecars.networking.istio.io \
  telemetries.telemetry.istio.io \
  trafficextensions.extensions.istio.io \
  virtualservices.networking.istio.io \
  wasmplugins.extensions.istio.io \
  workloadentries.networking.istio.io \
  workloadgroups.networking.istio.io
kubectl --context kind-dso-tap delete namespace istio-system --wait=true --timeout=300s
kubectl --context kind-dso-tap get namespaces
kubectl --context kind-dso-tap get crd
helm list --all-namespaces --all --kube-context kind-dso-tap
kubectl --context kind-dso-tap get deployment dso-tap-nginx -n default
kubectl --context kind-dso-tap get nodes
```

Helm explicitly reported that all 15 CRDs were retained due to resource policy. The retained names matched the installation baseline; only those named CRDs were deleted. CRD deletion is cluster-scoped and removes associated custom resources, so this approach must not be blindly repeated in shared environments.

| Baseline check | Before | After |
|---|---|---|
| Namespaces | 5 | 5, all Active |
| CRDs | 0 | 0 |
| Helm releases | 0 | 0 |
| Original Nginx | 1/1 available | 1/1 available |
| Node | Ready | Ready, v1.32.2 |

## Problems encountered and lessons learned

| Observation | Resolution and lesson |
|---|---|
| Chart metadata lacked Kubernetes compatibility information | Consult rendered official support matrix; pin compatible versions. |
| 1.31 listed in documentation but not found in chart search | Use available compatible 1.30.8 for this temporary lab; discrepancy root cause unverified. |
| Some Bookinfo pods initially initializing | Wait for readiness rather than assuming failure. |
| Plaintext request reset | Expected negative test; change policy and restore it to isolate the cause. |
| Helm retained CRDs | Inspect baseline and delete only lab-owned resources. |

Kubernetes provides connectivity; service mesh adds communication management, security and telemetry capabilities. DestinationRule defines subsets, VirtualService selects routing, PeerAuthentication controls inbound mTLS. Helm simplifies lifecycle management but uninstall does not guarantee complete resource removal.

## How to explain it to an evaluator

I deployed Istio with Helm on a local Kubernetes cluster and verified automatic Envoy sidecar injection across six Bookinfo pods. I used DestinationRule and VirtualService to direct all twelve tested requests to a specific service version without changing application code. I demonstrated STRICT mTLS enforcement using a non-mesh client and an A-B-A policy experiment: rejected, accepted, rejected. Finally, I removed the lab resources, including retained CRDs, and verified the original cluster and Nginx deployment remained healthy.

## Scope and limitations

Sidecar mode only; ambient mode, ingress gateway, retry, timeout, circuit breaker, authorization policies and observability dashboards were not implemented. Traffic testing was functional, not a load test. No packet capture or certificate inspection was performed. Nginx availability was checked but HTTP was not retested. Helm repository configuration and possible cached images were retained. No unresolved technical blockers.

## References

- https://istio.io/latest/docs/releases/supported-releases/
- https://istio.io/latest/docs/setup/install/helm/
- https://github.com/istio/istio/tree/1.30.8/samples/bookinfo

**Hands-on and cleanup verification: PASS.**
