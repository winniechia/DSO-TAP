# Continuous Delivery

**Competency:** CI/CD - Continuous Delivery  
**Lab date:** November 30, 2026  
**Result:** Hands-on verification passed; local lab resources cleaned up.

## Quick Navigation & Live Evidence

[![Upstream Software Factory CI](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

The badge reflects upstream CI, not a hosted Continuous Delivery workflow.

| Resource | Evidence |
|---|---|
| Deployment | [deployment.yaml](deployment.yaml) |
| Service | [service.yaml](service.yaml) |
| Manual release gate | [release.sh](release.sh) |
| Lab configuration commit | [8521069](https://github.com/winniechia/DSO-TAP/commit/8521069) |
| Application | [app.py](../Software-Factory/app.py) |
| Tests | [test_app.py](../Software-Factory/test_app.py) |
| Container build | [Dockerfile](../Software-Factory/Dockerfile) |
| Upstream workflow | [software-factory.yml](../../.github/workflows/software-factory.yml) |
| CI dashboard | [GitHub Actions](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml) |
| Selected artifact CI run | [46555808950](https://github.com/winniechia/DSO-TAP/actions/runs/46555808950) |
| Alternate artifact CI run | [46522116937](https://github.com/winniechia/DSO-TAP/actions/runs/46522116937) |
| Registry | [GHCR package](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory) |
| Prior competencies | [Software Factory](../Software-Factory/README.md), [Continuous Integration](../Continuous-Integration/README.md) |
| Hosted CD dashboard | N/A - delivery exercise executed locally in kind |

## Third-Grade Analogy: The School Cookie Factory

A school cookie factory makes a batch of cookies, checks its quality, and stores it in a warehouse. A sample from that batch goes to a tasting classroom. Once the sample passes inspection, the principal decides whether the batch may be distributed to students. If approval is denied, distribution stops. If a different batch has already been distributed and needs replacement, the school can return to an earlier approved batch.

The key idea is to use the same identified batch rather than bake a different batch after testing.

| Everyday concept | Technical concept |
|---|---|
| Cookie factory | Software Factory |
| Automated quality inspection | Continuous Integration |
| Finished batch | Container image |
| Warehouse | GHCR |
| Unique batch identifier | SHA-256 image digest |
| Tasting classroom | Staging environment |
| Distribution classroom | Simulated production environment |
| Separate classrooms | Kubernetes namespaces |
| Tasting check | Smoke test |
| Distribution checklist | Release script |
| Principal's approval | Manual approval gate |
| Principal's refusal | Release rejection |
| Distribution | Release |
| Return to earlier batch | Rollback |
| Distribution history | Deployment revision |
| Clean up classrooms | Resource cleanup |

The principal is an analogy for a decision point, not an independently authenticated approver in this lab.

## Objective and Architecture

Extend the existing automated CI pipeline with digest-pinned staging deployment, a scripted validation and manual promotion gate, and verified rollback in a local Kubernetes cluster.

```text
Source -> GitHub Actions -> tests / build / vulnerability scan
       -> GHCR verified artifact
       -> manually initiated staging deployment
       -> release script: rollout check + smoke test
       -> manual decision
          REJECT  -> stop
          APPROVE -> apply production manifests -> rollout check
       -> separate production smoke test
       -> controlled rollback exercise
```

Continuous Delivery keeps changes releasable and can retain a human production decision. Continuous Deployment removes that routine manual release decision. This lab demonstrates delivery concepts; it is not a fully automated staging pipeline.

## Environment and Artifact Selection

- Ubuntu under WSL2, Docker Desktop, existing kind cluster and context `kind-dso-tap`.
- Kubernetes v1.32.2, node `dso-tap-control-plane`.
- Separate namespaces: `dso-tap-cd-staging` and `dso-tap-cd-production`.
- Original default namespace Nginx deployment preserved.
- No AWS resources created; no self-hosted runner attached to the public repository.

The selected artifact was published by successful upstream CI run 46555808950, associated with merge commit `2f3a8cc56c0c2fd32c52e37b74541daba9700d3a`.

```text
ghcr.io/winniechia/dso-tap-software-factory@sha256:1477ec3a9680d4f08e78c7c9e48049183befdd98024c890cac8294aa4a00acb6
```

The alternate artifact used for the rollback exercise was previously CI-verified and runtime-tested in the Software Factory lab:

```text
ghcr.io/winniechia/dso-tap-software-factory@sha256:9a5b34ee6fe18df83b70e45d9678c36bf4220370c57be74293bc582beb7b7363
```

The alternate image is associated with commit `4aabae7a31564a441a8816fc521747dfe8316b3b`. A digest identifies image content rather than a mutable tag. No new image was built during this delivery exercise.

## Steps Taken and Lessons Learned

### 1. Verify baseline and retrieve the artifact

```bash
git -C ~/DSO-TAP status
kubectl config current-context
kubectl get nodes -o wide
kubectl get deployments -n default
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api users/winniechia/packages/container/dso-tap-software-factory/versions --jq '.[] | {digest: .name, tags: .metadata.container.tags}'
docker pull ghcr.io/winniechia/dso-tap-software-factory@sha256:1477ec3a9680d4f08e78c7c9e48049183befdd98024c890cac8294aa4a00acb6
kubectl get namespaces
```

Observed: clean main branch, correct context, Ready node, original Nginx 1/1, five baseline namespaces, registry tag-to-digest mapping, and successful digest-pinned pull. The isolated GH configuration preserves the separate account configuration.

### 2. Create environments and declarative configuration

```bash
kubectl create namespace dso-tap-cd-staging
kubectl create namespace dso-tap-cd-production
mkdir -p ~/DSO-TAP/CI-CD/Continuous-Delivery
```

Created the linked Deployment and Service manifests. Deployment specifies one replica, a digest-pinned image, port 8080, and HTTP readiness and liveness probes on /health. ClusterIP Service maps port 80 to 8080 and selects the application Pods.

Namespaces separate names and resource scopes, but do not by themselves provide network or security isolation.

### 3. Validate and deploy staging

```bash
kubectl apply --dry-run=server -n dso-tap-cd-staging -f ~/DSO-TAP/CI-CD/Continuous-Delivery/deployment.yaml -f ~/DSO-TAP/CI-CD/Continuous-Delivery/service.yaml
kubectl apply -n dso-tap-cd-staging -f ~/DSO-TAP/CI-CD/Continuous-Delivery/deployment.yaml -f ~/DSO-TAP/CI-CD/Continuous-Delivery/service.yaml
kubectl rollout status deployment/software-factory -n dso-tap-cd-staging --timeout=120s
kubectl get pods -n dso-tap-cd-staging -o wide
```

Server dry run accepted both manifests without persisting them. Actual apply created both resources. Rollout succeeded and Pod software-factory-5c979ff8d5-k6r94 was 1/1 Running with zero restarts at inspection.

```bash
kubectl run cd-smoke-test -n dso-tap-cd-staging --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl --fail --silent --show-error --max-time 15 --write-out '\nHTTP Status: %{http_code}\n' http://software-factory/health
kubectl get deployments,pods,services -n dso-tap-cd-production
```

Observed staging response:

```text
{"status":"healthy"}
HTTP Status: 200
```

The temporary test Pod was deleted. Production had no deployments, Pods or services before approval.

### 4. Implement and exercise manual promotion

The linked Bash script checks the current context, waits for staging rollout, runs a temporary curl Pod, requests the literal APPROVE, applies the same local manifests to production, and waits for production rollout. Other input cancels the release with exit 1 in the script. Bash strict mode helps stop execution on command errors. The script is invoked with Bash rather than requiring executable permissions.

```bash
bash -n ~/DSO-TAP/CI-CD/Continuous-Delivery/release.sh
bash ~/DSO-TAP/CI-CD/Continuous-Delivery/release.sh
```

Syntax check passed. First interactive invocation received APPROVE and created the production Deployment and Service. Rollout completed.

```bash
kubectl run cd-production-smoke-test -n dso-tap-cd-production --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl --fail --silent --show-error --max-time 15 --write-out '\nHTTP Status: %{http_code}\n' http://software-factory/health
kubectl get deployments -A -o custom-columns='NAMESPACE:.metadata.namespace,NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image'
```

Production returned healthy and HTTP 200. Both deployment specifications referenced the same selected digest. This is configured image identity evidence, not a separate runtime imageID comparison.

A second interactive invocation received APPROVE again. Both resources were reported unchanged and rollout succeeded, demonstrating idempotent application of the same manifests.

```bash
bash ~/DSO-TAP/CI-CD/Continuous-Delivery/release.sh <<< "REJECT"
kubectl get deployment software-factory -n dso-tap-cd-production -o custom-columns='NAME:.metadata.name,READY:.status.readyReplicas,REVISION:.metadata.annotations.deployment\.kubernetes\.io/revision,IMAGE:.spec.template.spec.containers[0].image'
```

Observed: staging validation passed, the temporary Pod was removed, and the script printed "Release cancelled. Production unchanged." Production inspection showed one ready replica, revision 1 and the selected digest. The shell exit status was not separately captured. Rejection was tested against an existing production deployment, not an empty one.

### 5. Practice rollback

```bash
kubectl rollout history deployment/software-factory -n dso-tap-cd-production
kubectl set image deployment/software-factory -n dso-tap-cd-production software-factory=ghcr.io/winniechia/dso-tap-software-factory@sha256:9a5b34ee6fe18df83b70e45d9678c36bf4220370c57be74293bc582beb7b7363
kubectl rollout status deployment/software-factory -n dso-tap-cd-production --timeout=120s
kubectl rollout undo deployment/software-factory -n dso-tap-cd-production --to-revision=1
kubectl rollout status deployment/software-factory -n dso-tap-cd-production --timeout=120s
kubectl get deployment software-factory -n dso-tap-cd-production -o custom-columns='NAME:.metadata.name,READY:.status.readyReplicas,REVISION:.metadata.annotations.deployment\.kubernetes\.io/revision,IMAGE:.spec.template.spec.containers[0].image'
```

Baseline history showed revision 1. Alternate image update and rollout succeeded. Rollback to revision 1 succeeded, followed by successful rollout. Final inspection showed one ready replica, revision 3, and the original selected digest.

The intermediate revision 2 is inferred from the sequence; it was not separately queried. This was a controlled rollback exercise using direct kubectl access, not a normal approved release or a response to an actual outage.

```bash
kubectl run cd-rollback-smoke-test -n dso-tap-cd-production --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl --fail --silent --show-error --max-time 15 --write-out '\nHTTP Status: %{http_code}\n' http://software-factory/health
```

Observed healthy response, HTTP 200 and temporary Pod deletion. Rollback restored the previous Pod template without rebuilding the image.

### 6. Clean up and verify baseline

```bash
kubectl --context kind-dso-tap delete namespace dso-tap-cd-staging dso-tap-cd-production
kubectl --context kind-dso-tap get namespaces,deployments,nodes -A
```

Both lab namespaces deleted. Final observed baseline:

| Resource | Result |
|---|---|
| default, kube-node-lease, kube-public, kube-system, local-path-storage | All five Active |
| dso-tap-nginx | 1/1 ready, 1 available |
| coredns | 2/2 ready, 2 available |
| local-path-provisioner | 1/1 ready, 1 available |
| dso-tap-control-plane | Ready, v1.32.2 |

Retained the cluster, local images, registry artifacts and lab configuration. No LFM resources were targeted. No post-cleanup application HTTP test of the original Nginx or independent LFM health audit was performed.

### 7. Publish configuration

```bash
git -C ~/DSO-TAP status --short
git -C ~/DSO-TAP add CI-CD/Continuous-Delivery/deployment.yaml CI-CD/Continuous-Delivery/service.yaml CI-CD/Continuous-Delivery/release.sh
git -C ~/DSO-TAP commit -m "Add Continuous Delivery manifests and manual release gate"
git -C ~/DSO-TAP push origin main
```

Commit 8521069 added three files and 90 lines. Push succeeded. All three files were subsequently read back from GitHub. This directory is outside the existing workflow's path filters; no new CI run is claimed for this documentation or configuration commit.

## Problems Encountered and Troubleshooting

| Issue | Cause and resolution |
|---|---|
| Deployment label query returned only headers | The app label is on the Pod template, not Deployment metadata. Removed the Deployment label filter and inspected all deployments. |
| Intended rejection entered as APPROVE twice | Interactive input selected the approval path. First approval created production; second was unchanged. Used a Bash here-string to supply REJECT deterministically. |
| Rollback requires earlier revision | Initial history contained only revision 1. Temporarily changed to an earlier verified image, waited for rollout, then restored revision 1. |

## Evidence Summary

| Check | Observed result |
|---|---|
| Upstream artifact | Successful CI run and matching registry digest |
| Staging validation | Server dry run accepted; rollout successful |
| Staging health | HTTP 200, healthy |
| Production before approval | No deployments, Pods or services |
| Approval | Deployment and Service created; rollout successful |
| Production health | HTTP 200, healthy |
| Artifact consistency | Both deployment specifications referenced identical digest |
| Repeated approval | Both resources unchanged |
| Rejection | Cancellation message; revision 1, selected digest and one ready replica retained |
| Alternate rollout | Successful |
| Rollback | Successful; revision 3 and original digest |
| Post-rollback health | HTTP 200, healthy |
| Cleanup | Both lab namespaces removed; baseline node and deployments ready |

## Limitations and Future Improvements

- The manual gate is a local process control, not independent approval, RBAC enforcement, or a security boundary. Direct kubectl access can bypass it, as demonstrated in the rollback exercise.
- The script does not automatically compare the staging image digest with the manifest before promotion. Actual matching deployment specifications were verified separately. Add a fail-closed identity check before treating this as a robust release gate.
- The scripted curl check uses --fail but does not strictly assert HTTP 200 or the JSON health value. Separate smoke tests observed both. Strengthen automated assertions and pin the smoke-test image by digest.
- Staging deployment is manually initiated. Upstream CI is automated, but there is no hosted CD workflow, automatic staging trigger, independent approval service, or automatic rollback.
- Both environments share one local cluster. This is simulated production, not an enterprise production system.
- Rollback was planned and controlled; no failure injection or automatic recovery was tested.
- No independent billing audit was performed. No AWS resources were created for this lab.

## How to Explain It

I extended my existing Software Factory and Continuous Integration pipeline into a local Continuous Delivery lab. I retrieved a CI-verified container image from GHCR and deployed it to staging using a SHA-256 digest. A Bash release script checked staging rollout and health before requesting manual approval to apply production manifests.

I demonstrated approval, repeated deployment, rejection, and a controlled Kubernetes rollback. I separately verified that staging and production used the same configured image digest and that the restored application returned HTTP 200. I then removed the lab namespaces and verified the original cluster baseline.

The lab demonstrates artifact promotion and a human release decision, while recognizing that a production-grade implementation needs enforced approval, automated artifact identity validation and stronger smoke tests.

## 30-Second Demo Summary

CI built, tested, scanned and published an image to GHCR. I deployed that exact digest to staging, verified health, and used a manual approval script to promote the same manifest to simulated production. I demonstrated rejection without changing the observed production revision or image, then practiced rollback and verified HTTP 200. Finally, I removed both lab namespaces and confirmed the original cluster remained ready.
