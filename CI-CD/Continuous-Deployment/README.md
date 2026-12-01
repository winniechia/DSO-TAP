# Continuous Deployment

[![Software Factory - main push](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

**Hands-on result:** PASS — automatic deployment to an isolated, ephemeral Kubernetes cluster, verified November 30, 2026 (Pacific time). This is a deployment automation demonstration, not a persistent production service.

## Quick Navigation & Live Evidence

| Resource | Link |
|---|---|
| Application source | [app.py](../Software-Factory/app.py) |
| Automated tests | [test_app.py](../Software-Factory/test_app.py) |
| Container build | [Dockerfile](../Software-Factory/Dockerfile) |
| Pipeline configuration | [software-factory.yml](../../.github/workflows/software-factory.yml) |
| Deployment manifest | [deployment.yaml](deployment.yaml) |
| Service manifest | [service.yaml](service.yaml) |
| Deployment automation | [deploy.sh](deploy.sh) |
| Live workflow dashboard | [GitHub Actions](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml) |
| Container registry | [GHCR package](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory) |
| Initial implementation | [PR #2](https://github.com/winniechia/DSO-TAP/pull/2) |
| Initial PR validation | [Run 46578013919](https://github.com/winniechia/DSO-TAP/actions/runs/46578013919) |
| Intentional test failure | [Run 46578326064](https://github.com/winniechia/DSO-TAP/actions/runs/46578326064) |
| Recovery | [Run 46578546118](https://github.com/winniechia/DSO-TAP/actions/runs/46578546118) |
| Initial deployment failure | [Run 46578695530](https://github.com/winniechia/DSO-TAP/actions/runs/46578695530) |
| Digest correction | [PR #3](https://github.com/winniechia/DSO-TAP/pull/3) |
| Correction validation | [Run 46579488979](https://github.com/winniechia/DSO-TAP/actions/runs/46579488979) |
| Successful end-to-end run | [Run 46579682940](https://github.com/winniechia/DSO-TAP/actions/runs/46579682940) |
| Deployment job logs | [Job 142411200406](https://github.com/winniechia/DSO-TAP/actions/runs/46579682940/job/142411200406) |
| Verified merge commit | [29bbaa2](https://github.com/winniechia/DSO-TAP/commit/29bbaa2b630f6acee664471ec4f6b771c3d9efc2) |
| Persistent deployment dashboard | N/A — temporary cluster deleted after verification |

The badge reflects the current main-push workflow status, not a permanently running application. Historical runs provide the evidence for this lab.

## Third-Grade Analogy: The Automatic Bakery

Imagine a bakery that makes bread from a recipe. Workers inspect each loaf and check food safety. Approved bread is packaged and given a unique identification label. Previously, a manager had to approve delivery to the shop. Now an automated conveyor delivers approved bread to a temporary test shop, checks that it is available, and closes the test shop when the demonstration is finished. A failed inspection stops the conveyor. A wrong address is rejected rather than sending bread to the wrong shop.

| Bakery | Technical term |
|---|---|
| Recipe | Source code |
| Recipe change request | Pull request |
| Baking | Build |
| Taste test | Automated testing |
| Food safety inspection | Trivy vulnerability scan |
| Inspection checkpoint | Quality gate |
| Packaged bread | Container image |
| Warehouse | GHCR |
| Unique product identifier | SHA-256 image digest |
| Automatic conveyor | GitHub Actions |
| Temporary test shop | Ephemeral kind cluster |
| Stocking the shelf | Kubernetes Deployment |
| Collection counter | Kubernetes Service |
| Checking the shelf | Rollout verification |
| Checking the product | Smoke test |
| Closing the test shop | Cluster cleanup |

## Learning Objective

Extend the existing [Software Factory](../Software-Factory/README.md), [Continuous Integration](../Continuous-Integration/README.md), and [Continuous Delivery](../Continuous-Delivery/README.md) exercises with an automatic deployment stage. Demonstrate that an eligible main push can build, test, scan, publish and deploy the verified image without a separate manual deployment approval.

## Architecture

```text
Pull request -> build-test-scan -> review and merge
                                      |
                                      v
                                  main push
                                      |
                         build-test-scan
                    pytest -> Docker -> Trivy
                                      |
                          verified image artifact
                                      |
                                   publish
                          GHCR push -> digest output
                                      |
                                    deploy
                         temporary hosted kind cluster
                    Deployment -> Service -> rollout
                         digest check -> smoke test
                          evidence -> cluster cleanup
```

Build once per workflow run and transfer the verified artifact to the publish job. The deployment job pulls the published digest rather than rebuilding the application. Pull requests and manual workflow dispatches do not meet the main-push condition for publishing and deployment. Job dependencies also require upstream success.

## Environment and Configuration

| Component | Configuration or observed result |
|---|---|
| Repository | winniechia/DSO-TAP |
| Application | Python Flask, Gunicorn, four automated tests |
| Build | Docker |
| Security gate | Trivy, HIGH and CRITICAL vulnerabilities, exit code 1 |
| Artifact | verified-container-image, retention one day |
| Registry | ghcr.io/winniechia/dso-tap-software-factory |
| Hosted runner | ubuntu-latest; observed Ubuntu 26.04.1 LTS |
| Temporary cluster | dso-tap-auto |
| Hosted Kubernetes | v1.37.0, one Ready control-plane node |
| Context | kind-dso-tap-auto |
| Namespace | dso-tap-auto-deploy |
| Application port | 8080 |
| Service | ClusterIP, port 80 to target port 8080 |
| Local cluster retained | dso-tap, Kubernetes v1.32.2 |

The public repository uses GitHub-hosted runners, not a self-hosted runner attached to the local machine. The deploy job has contents-read permission; the publish job additionally has packages-write permission. No deployment resources were created in the user's AWS account. The hosted runner log identifies AWS as its underlying provider.

## Steps Taken

### 1. Prepare the repository and deployment configuration

Confirmed a clean main branch, inspected the existing workflow, and created the feature branch:

```bash
git -C ~/DSO-TAP status
git -C ~/DSO-TAP switch -c cd/automatic-deployment
mkdir -p ~/DSO-TAP/CI-CD/Continuous-Deployment
```

Created deployment.yaml with one replica, an image placeholder, matching selectors and labels, container port 8080, and readiness and liveness probes on /health. Readiness starts after two seconds and repeats every five seconds; liveness starts after five seconds and repeats every ten seconds. Created service.yaml with a ClusterIP service routing port 80 to port 8080.

Created deploy.sh using strict Bash options, an immutable GHCR reference guard, an exact Kubernetes context guard, namespace creation, manifest substitution, rollout verification, configured digest comparison and an in-cluster smoke test.

### 2. Validate the deployment safeguards

```bash
bash -n ~/DSO-TAP/CI-CD/Continuous-Deployment/deploy.sh
bash ~/DSO-TAP/CI-CD/Continuous-Deployment/deploy.sh ghcr.io/winniechia/dso-tap-software-factory:latest
```

Syntax validation passed. The mutable tag was rejected with:

```text
ERROR: A valid immutable image digest is required.
```

Invoked the script with the previously verified delivery digest while the local context was active. The script rejected the context:

```text
ERROR: Unexpected Kubernetes context.
```

Both guards run before namespace creation. The individual shell exit codes were not separately captured.

### 3. Extend the workflow

Added the Continuous-Deployment directory to push and pull-request path filters. Added a publish job output and a deploy job with a dependency on publish, a main-push condition, a 15-minute timeout and contents-read permission.

The deploy job creates the temporary cluster with:

```bash
kind create cluster --name dso-tap-auto --wait 120s
kubectl config current-context
kubectl get nodes
```

It passes the publish output to deploy.sh through VERIFIED_IMAGE. Evidence collection and cluster cleanup use always() so that they are attempted even after an earlier failure.

Committed the initial four files in [03fa367](https://github.com/winniechia/DSO-TAP/commit/03fa367), pushed the branch and opened PR #2.

### 4. Demonstrate PR quality checks and recovery

The initial PR run 46578013919 passed build-test-scan in 39 seconds. Publish and deploy were skipped.

Added a deliberately failing test with the message "Intentional quality gate failure" in commit [cad1059](https://github.com/winniechia/DSO-TAP/commit/cad1059). Run 46578326064 failed: four tests passed, one failed, and pytest returned exit code 1. Publish and deploy were skipped.

Reverted the intentional failure using git revert --no-edit cad1059, producing [241d6d1](https://github.com/winniechia/DSO-TAP/commit/241d6d1). Recovery run 46578546118 passed. Merged PR #2.

This experiment directly demonstrates PR test failure and recovery. PR events independently exclude publish and deploy, so it does not independently prove the downstream behavior of a failing eligible main push. The needs dependencies provide that design constraint. No branch protection was active during this exercise.

### 5. Diagnose the initial deployment failure

Main run 46578695530 successfully built, scanned and published the image. The temporary cluster was created, but deployment failed because the publish job passed a local repository name instead of the required GHCR-qualified reference:

```text
dso-tap-software-factory@sha256:53e42afc3687980deffce768e425ab2bdad79e1392cd38a13d296fe609568002
ERROR: A valid immutable image digest is required.
```

The guard correctly stopped execution before creating the deployment namespace. Evidence collection and cleanup steps reported success.

### 6. Correct registry digest propagation

Switched to main, pulled the merged implementation, and created fix/deployment-image-digest. Replaced the first-entry RepoDigests inspection with extraction from the successful registry push output.

```bash
set -o pipefail
docker push "$IMAGE:<commit-sha>" | tee /tmp/push.log
DIGEST=$(sed -nE 's/.*digest: (sha256:[a-f0-9]{64}).*/\1/p' /tmp/push.log | tail -n 1)
if [[ ! "$DIGEST" =~ ^sha256:[a-f0-9]{64}$ ]]; then
    echo "ERROR: Registry digest not found."
    exit 1
fi
DIGEST_REF="$IMAGE@$DIGEST"
echo "image=$DIGEST_REF" >> "$GITHUB_OUTPUT"
```

The example uses a placeholder for the commit SHA; the actual workflow uses the GitHub SHA expression. pipefail prevents a successful tee command from masking a failed push. The format guard rejects missing or malformed digests. GITHUB_OUTPUT exposes the qualified reference as a step output, then a job output, then the downstream deployment input.

Committed [a2780ee](https://github.com/winniechia/DSO-TAP/commit/a2780ee), pushed the fix and opened PR #3. Run 46579488979 passed build-test-scan in 48 seconds. Merged PR #3.

### 7. Verify automatic deployment

Main push run 46579682940 completed successfully:

| Job | Duration | Result |
|---|---:|---|
| build-test-scan | 39 seconds | PASS |
| publish | 16 seconds | PASS |
| deploy | 70 seconds | PASS |

The verified merge commit was 29bbaa2b630f6acee664471ec4f6b771c3d9efc2.

The deployment log recorded the following qualified reference:

```text
ghcr.io/winniechia/dso-tap-software-factory@sha256:0cd0cd1b2bf3e9e009f1af01b6594cb22c187397a1565cd1dc49722a717ef217
```

The script substituted this reference into the manifest, applied the Deployment and Service, waited up to 180 seconds for rollout, and compared the configured Deployment image with the input reference.

The smoke test used curlimages/curl:8.12.1 in a temporary Pod. It requested http://software-factory/health, checked HTTP status 200 and matched the healthy status field in the response.

Observed log excerpts:

```text
deployment "software-factory" successfully rolled out
Image digest verified.
{"status":"healthy"}
HTTP Status: 200
pod "auto-smoke-13706" deleted from dso-tap-auto-deploy namespace
Automatic deployment completed successfully.
```

| Evidence | Observed result |
|---|---|
| Kubernetes node | Ready, v1.37.0 |
| Deployment | 1/1 Ready, 1 available |
| Pod | software-factory-5d967857b9-txxvx |
| Pod status | Running, 1/1 Ready, zero restarts |
| Service | ClusterIP, 80/TCP |
| Configured digest | Matches deployment input |
| Health endpoint | HTTP 200, healthy |
| Smoke test Pod | Deleted |
| Temporary cluster cleanup | Deleted nodes: ["dso-tap-auto-control-plane"] |

No manual deployment approval or local deployment command was needed after the main merge.

### 8. Verify local environment and clean up Git

```bash
kubectl --context kind-dso-tap get nodes,deployments -A
git -C ~/DSO-TAP switch main
git -C ~/DSO-TAP pull --ff-only origin main
git -C ~/DSO-TAP branch -d cd/automatic-deployment fix/deployment-image-digest
git -C ~/DSO-TAP push origin --delete cd/automatic-deployment fix/deployment-image-digest
git -C ~/DSO-TAP status
```

The local node remained Ready on v1.32.2. The original Nginx Deployment remained 1/1 available, CoreDNS 2/2 and local-path-provisioner 1/1. The local main branch fast-forwarded to 29bbaa2. Both merged feature branches were deleted locally and remotely. The final working tree was clean and synchronized before documentation publication.

## Command Reference

| Command or construct | Purpose |
|---|---|
| bash -n | Check shell syntax without executing the script |
| set -euo pipefail | Stop on errors, unset variables and failed pipeline commands |
| docker save / docker load | Transfer the built image between jobs |
| docker push | Publish the verified image to GHCR |
| tee | Preserve push output for digest extraction |
| sed / tail | Extract the last matching registry digest |
| GITHUB_OUTPUT | Export a step output for downstream jobs |
| needs | Express job dependencies |
| kind create cluster | Provision an isolated Kubernetes test cluster |
| kubectl config current-context | Verify the selected cluster |
| kubectl apply | Create or update Kubernetes resources |
| kubectl rollout status | Wait for deployment availability |
| kubectl get -o jsonpath | Read the configured image reference |
| curl / grep | Check HTTP status and expected response content |
| kind delete cluster | Remove the temporary cluster |
| gh pr checks / gh run watch | Observe PR and pipeline execution |
| git pull --ff-only | Synchronize without creating an unintended merge |
| git branch -d | Safely remove merged local branches |

## Troubleshooting and Lessons Learned

| Problem | Root cause | Resolution and lesson |
|---|---|---|
| Initial Python editing command failed | Unnecessary escaping of GitHub expressions caused an assertion failure | Corrected the string literals. No file was written before the failed assertion. Validate generated configuration before committing. |
| Intentional CI failure | Deliberately false test assertion | Reverted the test and verified recovery. Preserve failure evidence. |
| Initial deployment failure | First RepoDigests entry was a local image name | Extracted the registry push digest and constructed a fully qualified reference. Keep the safety guard rather than bypassing it. |

The most important lesson is that a failed deployment can demonstrate effective protection. Correct the upstream data rather than weakening validation. Build once, transfer the scanned artifact, deploy by immutable digest, isolate environments, use least privilege, verify application behavior after rollout, and clean up temporary resources.

## Continuous Integration vs. Continuous Delivery vs. Continuous Deployment

| Capability | CI | Delivery in this lab | Deployment in this lab |
|---|---|---|---|
| Automated build and tests | Yes | Yes | Yes |
| Automated security scan | Yes | Yes | Yes |
| Release-ready artifact | Possible | Yes | Yes |
| Separate deployment approval | Not applicable | Required | None |
| Automatic target deployment | Not required | After approval | After eligible main push |

Continuous Integration validates integrated changes. Continuous Delivery maintains release readiness and can retain an approval gate. Continuous Deployment automatically deploys eligible changes after successful checks. This exercise demonstrates the latter mechanism using a temporary target, not a permanent production environment.

## How to Explain It to an Evaluator

I extended my existing Software Factory pipeline to implement Continuous Deployment using GitHub Actions, Docker, GHCR, Trivy and Kubernetes. After a change is merged into main, the pipeline automatically builds, tests, scans, publishes and deploys the verified container image using its immutable SHA-256 digest. I implemented context validation, rollout verification and automated application health checks. When the first deployment failed because of an incorrect registry reference, I corrected the upstream digest propagation instead of bypassing the safety check. The corrected pipeline successfully deployed the application, returned HTTP 200 and a healthy response, and deleted its temporary Kubernetes cluster. The original local Kubernetes environment remained operational.

## 30-Second Demo

Open the workflow dashboard and select run 46579682940. Show the three successful jobs. Open the deployment job and show the qualified GHCR digest, successful rollout, HTTP 200, healthy response and deleted cluster node. Contrast the earlier failed run and PR #3 to demonstrate troubleshooting and safe recovery.

## Limitations and Design Decisions

- The target is ephemeral and is deleted after verification; no persistent production endpoint, production availability or production rollback was demonstrated.
- PR failure and recovery were observed; an eligible main-push failure was not deliberately introduced. No branch protection was active.
- The script verifies the configured Deployment image, not an independently queried container runtime imageID. The deployment log shows the propagated publish output; a separate registry digest audit was not performed.
- Digest extraction depends on Docker push output formatting and fails closed if no valid digest is found.
- The smoke test matches the expected response field with a regular expression rather than parsing JSON structurally.
- Evidence collection is best effort because its command ends with || true. Rollout and smoke testing are the actual deployment gates.
- Cluster deletion was recorded, but a separate post-deletion cluster listing was not performed.
- The local resource status was checked, not a fresh Nginx HTTP request or an independent LFM health audit.
- No user-owned AWS resources were provisioned; no independent billing audit was performed.
- Image signing, SBOM generation, persistent deployment monitoring and production authorization controls were outside scope. Runner defaults and several dependency references are mutable.
- README changes match the workflow path filter and can trigger another full deployment run. Historical evidence above refers to the verified implementation run.

## Hands-on Completion Checkpoint

All 24 reviewed hands-on phases passed, including the expected rejection tests, intentional failure and recovery, corrected deployment, health verification, cleanup and Git synchronization. The implementation review was approved before this documentation was published. No known outstanding implementation blocker remains.
