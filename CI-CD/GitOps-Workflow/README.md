# GitOps Workflow

**DSO-TAP | CI/CD | Hands-on lab completed November 30, 2026**

## Quick Navigation & Live Evidence

[![Upstream Software Factory CI/CD](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

The badge represents the upstream Software Factory pipeline, not the health of the GitOps application.

| Resource | Evidence |
|---|---|
| Application definition | [application.yaml](application.yaml) |
| Desired deployment | [deployment.yaml](manifests/deployment.yaml) |
| Service | [service.yaml](manifests/service.yaml) |
| Application source | [app.py](../Software-Factory/app.py) |
| Tests | [test_app.py](../Software-Factory/test_app.py) |
| Container build | [Dockerfile](../Software-Factory/Dockerfile) |
| Pipeline | [Workflow source](../../.github/workflows/software-factory.yml) / [Actions dashboard](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml) |
| Registry | [GHCR package](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory) |
| Upstream verified deployment | [Run 46579682940](https://github.com/winniechia/DSO-TAP/actions/runs/46579682940) |
| Initial GitOps configuration | [aa186734](https://github.com/winniechia/DSO-TAP/commit/aa18673452b0aa3360dbe92508f76673f772d4a5) |
| Scale to three | [06a00d9](https://github.com/winniechia/DSO-TAP/commit/06a00d986f33b34e3e98a84c0d1097c687f1c5e2) |
| Revert scaling | [e8d9b1f](https://github.com/winniechia/DSO-TAP/commit/e8d9b1f8c85639a6d0ccf05088593d4d6a6153ac) |
| Add pruning demonstration | [774adb0](https://github.com/winniechia/DSO-TAP/commit/774adb0) |
| Remove pruning demonstration | [e4844b1](https://github.com/winniechia/DSO-TAP/commit/e4844b1) |
| Architecture decision | [ADR-001](../../docs/architecture-decisions/ADR-001-cloud-independent-devsecops.md) |
| Live Argo CD dashboard | N/A after cleanup; historical local endpoint was https://localhost:8086 |
| New GitOps pipeline run | N/A; this lab reused an existing verified image. No new run was independently checked. |

## Third-Grade Analogy: The Classroom Robot

Imagine a teacher writes classroom instructions in a notebook. A robot checks the notebook and makes the classroom match it. If the notebook requires one desk and someone adds another, the robot removes the extra desk. If the teacher changes the notebook to three desks, the robot adds desks. Restoring the old instructions returns the classroom to one desk. Removing an item from the notebook tells the robot to remove that item.

| Classroom concept | Technical concept |
|---|---|
| Teacher | Developer |
| Notebook | Git repository |
| Written instructions | Declarative configuration |
| Required layout | Desired state |
| Current layout | Actual state |
| Robot | Argo CD |
| Classroom | Kubernetes cluster |
| Dedicated classroom | Namespace |
| Number of desks | Replicas |
| Comparing layouts | Reconciliation |
| Unplanned change | Configuration drift |
| Correcting drift | Self-healing |
| Following new instructions | Automated synchronization |
| Restoring old instructions | Git revert |
| Removing obsolete items | Automatic pruning |
| Inspection report | Argo CD dashboard |

## Objective and Architecture

Demonstrate pull-based deployment, automated synchronization, drift detection, self-healing, Git-driven scaling, configuration rollback, pruning, and controlled cleanup.

GitHub Actions builds, tests, scans and publishes the application image. Argo CD pulls declarative manifests from Git and reconciles Kubernetes resources. Kubernetes pulls the image from GHCR and runs the application. The GitOps lab does not require a self-hosted runner or a hosted runner connection to the local cluster.

```text
Developer -> GitHub -> GitHub Actions -> GHCR
                 |                       |
                 | manifests             | image
                 v                       v
              Argo CD ------------> Kubernetes
                    reconciliation
```

Software Factory standardizes the build process; Continuous Integration validates changes; Continuous Delivery prepares a release for manual approval; Continuous Deployment automatically deploys validated changes; GitOps continuously reconciles the declared deployment state. These are related capabilities, not five unrelated applications.

Argo CD is not an AWS Auto Scaling Group. Argo CD reconciles Git configuration; an ASG maintains EC2 capacity and replaces unhealthy instances. Kubernetes Deployments, ReplicaSets and autoscaling controllers cover some analogous workload capacity responsibilities, but are not exact equivalents.

## Environment

- Ubuntu under WSL2, Docker Desktop, existing kind cluster named dso-tap.
- Context: kind-dso-tap; Kubernetes v1.32.2; Helm v3.17.3.
- Argo CD Helm chart 10.20.2, application v3.6.3.
- Dedicated namespaces: argocd and dso-tap-gitops.
- Public GitHub repository and public GHCR image.
- Existing Nginx deployment preserved.
- Default non-HA Argo CD installation and default AppProject selected for this local learning exercise.

## Steps Taken and Lessons Learned

### 1. Establish baseline and install Argo CD

```bash
kubectl --context kind-dso-tap get nodes,deployments -A
kubectl --context kind-dso-tap get namespaces
helm version --short
helm repo add argo https://argoproj.github.io/argo-helm
helm search repo argo/argo-cd --versions | head -n 11
helm show chart argo/argo-cd --version 10.20.2
helm install argocd argo/argo-cd --version 10.20.2 --kube-context kind-dso-tap --namespace argocd --create-namespace --wait --timeout 10m
kubectl --context kind-dso-tap get pods,deployments,statefulsets,services -n argocd
```

The baseline contained five active namespaces and a Ready node. Nginx was 1/1, CoreDNS 2/2 and local-path-provisioner 1/1. The chart declared Kubernetes >=1.25.0-0, satisfied by the local version. Helm reported deployed, revision 1. Seven Argo CD component pods were Running, 1/1, with zero restarts; the Redis initialization pod completed. The server was a ClusterIP service, not publicly exposed.

Lesson: inspect compatibility and readiness before configuring applications. The declared minimum version is not a full compatibility certification.

### 2. Access the dashboard and secure initial credentials

```bash
kubectl --context kind-dso-tap port-forward svc/argocd-server -n argocd 8086:443
```

The local HTTPS dashboard opened in a Windows browser. The self-signed certificate warning was expected for this lab. The initial administrator password was retrieved from the Kubernetes Secret and decoded locally. It was accidentally disclosed in the conversation, so the user changed the password through the dashboard and confirmed the change. The credential is deliberately omitted from this document.

```bash
kubectl --context kind-dso-tap -n argocd delete secret argocd-initial-admin-secret
```

The Secret deletion succeeded. A fresh login using the replacement password was not independently tested.

Lesson: base64 is encoding, not encryption. Never paste credentials into chat, logs or Git. Rotate exposed credentials promptly. A local certificate exception is not appropriate for production.

### 3. Declare desired state in Git

The three linked YAML files were created and committed in aa186734. The Application points to main and the manifests directory, uses the in-cluster API, and enables automated pruning, self-healing and namespace creation. The Application definition sits outside the managed manifests directory.

The Deployment specifies one replica, container port 8080, readiness and liveness probes on /health, and the immutable image reference:

```text
ghcr.io/winniechia/dso-tap-software-factory@sha256:0cd0cd1b2bf3e9e009f1af01b6594cb22c187397a1565cd1dc49722a717ef217
```

The image was previously deployed successfully in upstream run 46579682940. The ClusterIP Service maps port 80 to 8080. Git status showed only the three intended new files before staging. The commit added 64 lines and was pushed to main.

Lesson: separate application artifacts from environment configuration. Digest pinning identifies the intended image without relying on a mutable tag.

### 4. Bootstrap the Application and verify pull-based deployment

```bash
kubectl --context kind-dso-tap apply -f ~/DSO-TAP/CI-CD/GitOps-Workflow/application.yaml
kubectl --context kind-dso-tap get applications -n argocd
kubectl --context kind-dso-tap get deployments,pods,services -n dso-tap-gitops
kubectl --context kind-dso-tap run gitops-smoke -n dso-tap-gitops --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl --fail --silent --show-error --max-time 15 -w '\nHTTP Status: %{http_code}\n' http://software-factory/health
```

Only the Application was applied directly. Argo CD created the target namespace, Deployment and Service from Git. Kubernetes emitted a nonblocking naming recommendation for the standard Argo CD resource finalizer.

Observed evidence: Application Synced and Healthy; Deployment 1/1; Pod software-factory-744d7788cd-jslhf Running, zero restarts; Service ClusterIP 10.96.42.57, port 80; health response {"status":"healthy"}, HTTP 200. The temporary curl pod was deleted. The dashboard also displayed Synced and Healthy.

Lesson: Synced describes agreement with Git; Healthy describes resource health. An HTTP smoke test provides additional functional evidence.

### 5. Demonstrate drift detection and self-healing

```bash
kubectl --context kind-dso-tap scale deployment software-factory -n dso-tap-gitops --replicas=2
kubectl --context kind-dso-tap get deployment software-factory -n dso-tap-gitops
kubectl --context kind-dso-tap get events -n argocd --field-selector involvedObject.name=software-factory --sort-by=.metadata.creationTimestamp
```

The scale command succeeded, but the next inspection already showed 1/1. Events at the same Git revision recorded Synced -> OutOfSync, automated synchronization, successful partial sync, OutOfSync -> Synced and recovery to Healthy. Two simultaneous running pods were not directly observed.

Lesson: manual changes can be overwritten when self-healing is enabled. Change Git for durable configuration changes.

### 6. Scale through Git

```bash
sed -i 's/replicas: 1/replicas: 3/' ~/DSO-TAP/CI-CD/GitOps-Workflow/manifests/deployment.yaml
git -C ~/DSO-TAP diff -- CI-CD/GitOps-Workflow/manifests/deployment.yaml
git -C ~/DSO-TAP commit -m "Scale GitOps application from one to three replicas" -- CI-CD/GitOps-Workflow/manifests/deployment.yaml
git -C ~/DSO-TAP push origin main
kubectl --context kind-dso-tap get deployment software-factory -n dso-tap-gitops --watch
```

Commit 06a00d9 changed only the replica count. The initial inspection still showed one replica; the watch subsequently showed 1/3, 2/3 and 3/3. Application status was Synced and Healthy at revision 06a00d986f33b34e3e98a84c0d1097c687f1c5e2. No manual sync or scale was needed.

Lesson: Git changes are reconciled asynchronously; a short delay is not necessarily a failure. The exact polling configuration was not inspected.

### 7. Roll back configuration through Git

```bash
git -C ~/DSO-TAP revert --no-edit 06a00d9
git -C ~/DSO-TAP push origin main
kubectl --context kind-dso-tap get deployment software-factory -n dso-tap-gitops --watch
```

Revert commit e8d9b1f restored one replica while preserving Git history. The watch showed 3/3, 3/1 and 1/1. Application status was Synced and Healthy at e8d9b1f8c85639a6d0ccf05088593d4d6a6153ac.

Lesson: revert the desired configuration rather than fighting the controller. This was a replica configuration rollback, not an image rollback.

### 8. Demonstrate automatic pruning

A harmless unused ConfigMap named gitops-prune-demo was added to the manifests directory, committed as 774adb0 and pushed. A watch confirmed its creation. The ConfigMap contained a purpose field describing the pruning demonstration.

```bash
git -C ~/DSO-TAP rm CI-CD/GitOps-Workflow/manifests/configmap.yaml
git -C ~/DSO-TAP commit -m "Remove ConfigMap to demonstrate Argo CD automatic pruning"
git -C ~/DSO-TAP push origin main
kubectl --context kind-dso-tap wait --for=delete configmap/gitops-prune-demo -n dso-tap-gitops --timeout=240s
kubectl --context kind-dso-tap get deployments,pods,services,configmaps -n dso-tap-gitops
```

Commit e4844b1 removed the file. The wait returned condition met. Final inspection showed the demonstration ConfigMap absent, kube-root-ca.crt preserved, Deployment 1/1, original application pod Running with zero restarts, and Service retained.

Lesson: pruning removes managed resources that are no longer declared in Git. Use a harmless resource for the demonstration and review destructive changes carefully.

### 9. Controlled cleanup

```bash
kubectl --context kind-dso-tap delete application software-factory -n argocd --timeout=180s
kubectl --context kind-dso-tap get deployments,pods,services -n dso-tap-gitops
kubectl --context kind-dso-tap delete namespace dso-tap-gitops --timeout=180s
helm uninstall argocd --kube-context kind-dso-tap --namespace argocd --wait --timeout 5m
kubectl --context kind-dso-tap get applications,applicationsets,appprojects -A
kubectl --context kind-dso-tap delete crd applications.argoproj.io applicationsets.argoproj.io appprojects.argoproj.io
kubectl --context kind-dso-tap delete namespace argocd --timeout=180s
```

Application deletion cascaded to managed resources: the inspection returned no deployments, pods or services. Helm uninstall retained three CRDs due to its resource policy. Inspection found only the default AppProject and no other Applications or ApplicationSets. Only those three Argo CD CRDs were deleted, including the remaining default project. Both lab namespaces were removed. The user confirmed stopping the local port-forward.

Lesson: uninstalling a Helm release does not necessarily delete retained CRDs. Inspect dependent custom resources before deleting cluster-scoped definitions.

### 10. Final environment verification

```bash
kubectl --context kind-dso-tap get nodes,namespaces,deployments,crd -A
helm list --kube-context kind-dso-tap -A
```

Observed: node Ready v1.32.2; five original namespaces Active; Nginx 1/1; CoreDNS 2/2; local-path-provisioner 1/1; no CRDs listed; Helm output contained headers only. Git configuration and history, the existing cluster and the Argo Helm repository were retained.

## Functional Evidence Summary

| Capability | Observed evidence | Result |
|---|---|---|
| Pull-based deployment | Application bootstrap created workload from Git | PASS |
| Automated sync | Synced and Healthy; automated sync events | PASS |
| Functional health | HTTP 200 and healthy JSON | PASS |
| Drift detection | Synced to OutOfSync event | PASS |
| Self-healing | Restored 1/1 at unchanged Git revision | PASS |
| Git-driven scaling | 3/3 at scaling commit | PASS |
| Configuration rollback | 1/1 at revert commit | PASS |
| Pruning | ConfigMap deletion condition met | PASS |
| Cascading cleanup | No managed workloads remained | PASS |
| Environment preservation | Baseline namespace and deployment readiness restored | PASS |

## Problems, Decisions and Limitations

- Initial admin credential exposure was addressed by user-confirmed password rotation and verified deletion of the initial Secret. No credential value is included.
- The standard finalizer produced a naming recommendation, not a blocking error. Cascading deletion was verified.
- Reconciliation was asynchronous. Watches and status checks were used instead of assuming immediate convergence.
- Helm retained CRDs by policy; targeted removal followed inspection of custom resources.
- Default AppProject permissions and non-HA configuration are learning defaults, not a hardened production design.
- No chart signature verification, independent replacement-password login, runtime imageID comparison, or direct observation of two simultaneously running drifted pods was performed.
- Final application resource readiness and pruning were verified, but the final Application sync revision and a post-pruning HTTP smoke test were not independently captured.
- The upstream pipeline was reused; no new GitOps-specific CI run was claimed. GitOps paths were outside the existing workflow path filters.
- The dashboard was local and has been removed. The upstream badge is not a live Argo CD health indicator.
- No immediate pre-install CRD inventory was captured in this lab; final output listed none.
- Original Nginx readiness was verified, not a fresh HTTP request. No comprehensive LFM or billing audit was performed. No AWS resources were provisioned for this lab.

## How to Explain It

I implemented a pull-based GitOps workflow using Argo CD, Kubernetes, GitHub and a previously verified GHCR image. Git defined the desired deployment state. I demonstrated automatic synchronization, drift detection, self-healing, Git-driven scaling, configuration rollback and pruning. I verified HTTP availability and performed controlled cleanup while preserving the original Kubernetes environment.

## 30-Second Demo Summary

GitHub Actions produces a verified container image. Argo CD reads deployment manifests from Git and reconciles Kubernetes. I demonstrated a manual replica change being corrected, a Git commit scaling the application to three replicas, a Git revert restoring one replica, and automatic deletion of a ConfigMap removed from Git. The application returned HTTP 200, and the original cluster remained ready after cleanup.

## Future AWS Rebuild

[ADR-001](../../docs/architecture-decisions/ADR-001-cloud-independent-devsecops.md) records the approved cloud-independent approach. Revisit this decision at the overall DSO-TAP final checkpoint and plan a separate AWS DevSecOps rebuild using ECR, EKS, IAM, Argo CD and CloudWatch. Compare portability, security, scalability, operations and cost. Keep the rebuild separate from LFM and establish cost, security and cleanup controls before provisioning. This is a planning commitment, not authorization to create paid resources.

## Completion Status

Hands-on execution and cleanup: complete. Core functional capabilities: 8/8 passed. Documentation review: approved by the learner. Repository readback and local synchronization are separate final handoff checks.
