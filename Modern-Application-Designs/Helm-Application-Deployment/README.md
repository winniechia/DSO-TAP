# Helm Application Deployment

## Competency Objective
Demonstrate ability to use Helm to deploy application to Kubernetes cluster.

Lab date: November 29, 2026. Hands-on deployment and cleanup verified.

## Third-Grade Analogy — Understanding Helm
Imagine Kubernetes is a school. Helm is the equipment manager, the repository is an equipment catalog, a chart is a reusable installation instruction booklet, and values are the teacher's customized requirements. A namespace is a classroom; a release is the installed equipment package; a revision is a recorded change to that package. Upgrade changes the equipment, rollback restores an earlier arrangement while recording a new revision, and uninstall removes the package. Port forwarding is a temporary passage to the classroom, not a way to build it. Kubernetes keeps the requested equipment in place. Namespaces provide logical isolation, not complete security boundaries.

| Technical Concept | Third-Grade Analogy |
|---|---|
| Kubernetes | School |
| Cluster | School campus |
| Namespace | Classroom |
| Helm | Equipment manager |
| Repository | Equipment catalog |
| Chart | Installation instruction booklet |
| Values | Teacher's customized requirements |
| Release | Installed equipment package |
| Revision | Recorded change |
| Upgrade | Change the equipment arrangement |
| Rollback | Restore an earlier arrangement and record a new change |
| Uninstall | Remove the equipment |
| Port Forwarding | Temporary access passage |
| Pod | Individual piece of installed equipment |

## Technical Concepts
Helm renders chart templates with values, submits resources to Kubernetes and tracks releases and revisions. Kubernetes controllers reconcile desired state. Chart version, application version and release revision are distinct. kubectl independently inspects resources; Helm manages the package lifecycle.

## Lab Environment
| Component | Configuration |
|---|---|
| Host | Windows / Ubuntu WSL2 |
| Runtime | Docker Desktop 29.5.3 |
| Cluster | kind dso-tap, Kubernetes v1.32.2 |
| Context | kind-dso-tap |
| Helm | v3.17.3, Linux amd64 |
| Chart / app version | podinfo/podinfo 6.4.0 |
| Release / namespace | podinfo / dso-tap-helm |
| Local / service port | 8085 / 9898 |
| AWS resources | None |

## Steps Actually Taken and Command Breakdown

### 1. Restore kubectl and verify cluster
```bash
ls -l /usr/local/bin/kubectl
ls -l /mnt/wsl/docker-desktop/cli-tools/usr/local/bin/kubectl
```
The first command revealed a symbolic link; the second initially returned No such file or directory. Restarting Docker Desktop restored the target.
```bash
docker info --format 'Server Version: {{.ServerVersion}}'
ls -l /mnt/wsl/docker-desktop/cli-tools/usr/local/bin/kubectl
kubectl get nodes
```
Docker server 29.5.3; dso-tap-control-plane Ready, v1.32.2. The existing cluster persisted.

### 2. Install and verify Helm
```bash
helm version
uname -m
curl -fL -o /tmp/helm-v3.17.3-linux-amd64.tar.gz https://get.helm.sh/helm-v3.17.3-linux-amd64.tar.gz
curl -fsSL -o /tmp/helm-v3.17.3-linux-amd64.tar.gz.sha256sum https://get.helm.sh/helm-v3.17.3-linux-amd64.tar.gz.sha256sum
(cd /tmp && sha256sum -c helm-v3.17.3-linux-amd64.tar.gz.sha256sum)
tar -xzf /tmp/helm-v3.17.3-linux-amd64.tar.gz -C /tmp
sudo install -m 0755 /tmp/linux-amd64/helm /usr/local/bin/helm
helm version
```
Helm was initially absent; architecture was x86_64. Downloaded the pinned binary and official checksum, preserved the original filename, verified SHA-256 (OK), extracted and installed the executable with permissions 0755. Verified v3.17.3. This is a lab pin, not a claim of current production support.

### 3. Discover and inspect chart
```bash
helm repo list
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update
helm search repo podinfo --versions
helm show chart podinfo/podinfo --version 6.4.0
helm show values podinfo/podinfo --version 6.4.0
```
Initially no repositories; added Podinfo and refreshed its index. Search listed available versions. Selected 6.4.0 for reproducibility, not because it was proven latest. Metadata: chart API v1, appVersion 6.4.0, kubeVersion >=1.23.0-0. Defaults: replicaCount 1, image ghcr.io/stefanprodan/podinfo:6.4.0, ClusterIP service, HTTP 9898, gRPC 9999, ingress and HPA disabled.

### 4. Deploy release
```bash
kubectl config current-context
kubectl create namespace dso-tap-helm
helm install podinfo podinfo/podinfo --version 6.4.0 --namespace dso-tap-helm --kube-context kind-dso-tap --wait --timeout 5m
kubectl --context kind-dso-tap get all -n dso-tap-helm
```
Confirmed context, created dedicated namespace and installed release revision 1. Explicit context and namespace reduce targeting errors; --version pins the chart; --wait waits for readiness within --timeout.
Evidence: STATUS deployed, Pod podinfo-5b474c4977-fnvmx 1/1 Running, zero restarts, Deployment 1/1, ReplicaSet 1/1/1, Service ClusterIP 10.96.171.183, ports 9898/TCP and 9999/TCP.

### 5. Verify HTTP connectivity
Ubuntu:
```bash
kubectl --context kind-dso-tap -n dso-tap-helm port-forward svc/podinfo 8085:9898
```
Windows PowerShell:
```powershell
curl.exe -i http://localhost:8085
```
Forwarding from 127.0.0.1:8085 and [::1]:8085 to 9898. After reopening the accidentally closed terminal and restarting forwarding, HTTP/1.1 200 OK returned JSON with hostname podinfo-5b474c4977-fnvmx, version 6.4.0 and message greetings from podinfo v6.4.0. The app's JSON revision is its Git commit, not a Helm revision. Used curl.exe to avoid PowerShell's curl alias. Stopped forwarding with Ctrl+C. Forwarding to a Service selects a backing Pod; it is not a load-balancing test.

### 6. Upgrade and inspect history
```bash
helm upgrade podinfo podinfo/podinfo --version 6.4.0 --namespace dso-tap-helm --kube-context kind-dso-tap --set replicaCount=3 --wait --timeout 5m
kubectl --context kind-dso-tap get all -n dso-tap-helm
helm history podinfo --namespace dso-tap-helm --kube-context kind-dso-tap
```
--set overrides the default replica count. Revision 2 deployed; three Pods (fnvmx, 8b926, nck2x) Running 1/1 each, zero restarts; Deployment 3/3 and ReplicaSet 3/3/3. Same ReplicaSet and ClusterIP. No chart or app version change.

### 7. Roll back and verify
```bash
helm rollback podinfo 1 --namespace dso-tap-helm --kube-context kind-dso-tap --wait --timeout 5m
kubectl --context kind-dso-tap get all -n dso-tap-helm
helm history podinfo --namespace dso-tap-helm --kube-context kind-dso-tap
```
Rollback was a success! Deployment 1/1, ReplicaSet 1/1/1, original Pod fnvmx Running with zero restarts, same ClusterIP. Retention of the original Pod was observed, not guaranteed by scaling.

| Revision | Local time | Operation | Status before uninstall | Replicas |
|---|---|---|---|---|
| 1 | 20:16:18 | Install complete | superseded | 1 |
| 2 | 20:37:37 | Upgrade complete | superseded | 3 |
| 3 | 20:40:51 | Rollback to 1 | deployed | 1 |

All revisions used chart and app version 6.4.0. Rollback creates a new revision rather than rewinding the revision number.

### 8. Uninstall and independently verify cleanup
```bash
helm uninstall podinfo --namespace dso-tap-helm --kube-context kind-dso-tap --wait --timeout 5m
kubectl --context kind-dso-tap get all -n dso-tap-helm
helm list --all --namespace dso-tap-helm --kube-context kind-dso-tap
kubectl --context kind-dso-tap delete namespace dso-tap-helm
kubectl --context kind-dso-tap get deployment dso-tap-nginx -n default
```
Observed: release "podinfo" uninstalled; No resources found in dso-tap-helm namespace; Helm list contained headers only; namespace "dso-tap-helm" deleted; existing dso-tap-nginx READY 1/1, UP-TO-DATE 1, AVAILABLE 1, AGE 31d. kubectl get all does not enumerate every resource type.
A subsequent port-forward attempt returned:
```text
Error from server (NotFound): namespaces "dso-tap-helm" not found
```
Expected after cleanup; no redeployment needed. Cluster, Helm CLI, repository and existing Nginx were intentionally retained.

## Problems Encountered, Root Cause and Resolution
| Symptom | Confirmed cause | Resolution |
|---|---|---|
| kubectl command not found | Symbolic link target unavailable | Restart Docker Desktop; verify target and node |
| Helm command not found | Helm not available in environment | Install checksum-verified binary |
| Port forwarding interrupted | Terminal closed | Restart port-forward process; HTTP 200 verified |
| Namespace NotFound after cleanup | Dedicated namespace intentionally deleted | Expected; no repair |

The deeper reason Docker Desktop's target was initially unavailable was not established. Working directory was not the cause.

## Lessons Learned and Best Practices
- Inspect executable paths and dependencies before reinstalling.
- Verify checksums and pin chart versions for reproducibility.
- Inspect chart compatibility and values before deployment.
- Specify context and namespace; use readiness waits and bounded timeouts.
- Verify actual resources and HTTP independently of Helm success messages.
- Configuration changes can create revisions without changing app versions.
- Rollback restores a previous release configuration as a new revision; Kubernetes reconciles replicas.
- Port forwarding is temporary access, not deployment.
- Uninstall using Helm and verify cleanup and unrelated workloads.
- For production, consider supported patched versions, version-controlled values, CI/CD or GitOps, RBAC, network policies, ingress or Gateway API, automated tests and HPA where appropriate. These are recommendations, not lab accomplishments.

## How to Explain It to an Evaluator
I installed and verified Helm, configured a chart repository, inspected metadata and values, and deployed Podinfo to a dedicated namespace in an existing kind cluster. I independently verified Kubernetes readiness and HTTP 200, upgraded from one replica to three, rolled back to one as revision 3, and uninstalled the release. I verified cleanup and preserved the existing Nginx deployment.

| Question | Answer |
|---|---|
| Why Helm rather than kubectl alone? | Helm manages reusable packages and release revisions; kubectl inspects underlying resources and also supports workload-level rollout operations. |
| Chart vs values vs release? | Package, configuration inputs, and installed instance respectively. |
| How did you customize deployment? | --set replicaCount=3 on helm upgrade. |
| How does rollback work? | Restore earlier configuration as a new revision. |
| How did you verify success? | Helm status/history, kubectl readiness, HTTP 200 and independent cleanup checks. |
| How would production differ? | Version-controlled values, supported versions, automated deployment and testing, appropriate networking and security controls. |

## 30-Second Demo Summary
I deployed Podinfo with Helm on a local kind Kubernetes cluster, verified readiness and HTTP 200, upgraded from one to three replicas, rolled back to one, and verified all three release revisions. I then uninstalled the application, verified cleanup and confirmed the original Nginx deployment remained available.

## Excel Competency Summary
Demonstrated Helm application deployment and lifecycle management on Kubernetes: checksum-verified installation, repository and chart inspection, isolated deployment, HTTP verification, upgrade, rollback, release history, uninstall and cleanup. Evidence: HTTP 200, replica counts 1 to 3 to 1 to 0, revisions 1–3, empty release list and existing Nginx 1/1 available.

## Final Checkpoint
Hands-on lab: PASS. Deployment, initial HTTP connectivity, scaling, rollback readiness/history, uninstall and cleanup verified. Existing Nginx readiness verified. Post-rollback HTTP and Nginx HTTP were not retested; no claim of production deployment or individual HTTP testing of all three replicas. Documentation publication verification and final learner review remain separate workflow checkpoints.
