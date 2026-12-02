# Auto Deployment

## Competency Requirement

Demo ability to set up and auto deployment of a software build to a test environment or production environment.

**Result: PASS — isolated test environment.** Hands-on verification: 16/16. Implementation merged in PR #6.

## Quick Navigation & Live Evidence

[![Auto Builds](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml/badge.svg?branch=main)](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml)

| Resource | Link |
|---|---|
| Workflow | [Auto Builds YAML](../../.github/workflows/auto-builds.yml) |
| Dashboard | [Workflow runs](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml) |
| Build source | [Build script](../Auto-Builds/build.sh) |
| Application | [Software Factory](../Software-Factory/) |
| Tests | [Order unit tests](../Auto-Unit-Testing/test_order.py) |
| Deployment | [Script](deploy.sh), [Deployment manifest](deployment.yaml), [Service manifest](service.yaml) |
| Initial success | [46804932863](https://github.com/winniechia/DSO-TAP/actions/runs/46804932863) |
| Expected failure | [46805660418](https://github.com/winniechia/DSO-TAP/actions/runs/46805660418) |
| Recovery | [46805914963](https://github.com/winniechia/DSO-TAP/actions/runs/46805914963) |
| PR validation | [46807375278](https://github.com/winniechia/DSO-TAP/actions/runs/46807375278) |
| Merge | [PR #6](https://github.com/winniechia/DSO-TAP/pull/6), [3854c8d](https://github.com/winniechia/DSO-TAP/commit/3854c8d) |
| Main deployment | [46808779980](https://github.com/winniechia/DSO-TAP/actions/runs/46808779980) |
| Registry | N/A — same-run archive transfer; no registry publication in this workflow |

Artifacts have one-day retention; historical logs and commit links provide evidence even after artifacts expire, subject to GitHub retention policies. The badge reflects current workflow status, not the historical assessment.

## Third-Grade Analogy: The Automatic Toy Factory

A toy factory has a manufacturing department and an exhibition department. The first checks the parts, assembles a toy and packages it with a fingerprint of the package contents. The second checks that fingerprint, opens a temporary showroom, displays the same toy and checks that it works. If a part fails inspection, the exhibition department never starts. Once the problem is corrected, the process runs again automatically. The showroom is removed afterward.

| Toy factory | Technical term |
|---|---|
| Automated production line | GitHub Actions pipeline |
| Manufacturing department | auto-build job |
| Parts inspection | Automated unit tests |
| Finished toy | Docker image |
| Package | Build artifact |
| Package fingerprint | SHA-256 checksum |
| Exhibition department | auto-deploy job |
| Wait for manufacturing success | needs: auto-build |
| Temporary showroom | Ephemeral kind cluster |
| Designated display area | Kubernetes namespace |
| Display instructions | Deployment manifest |
| Service window | Kubernetes Service |
| Check that the toy works | Smoke test |
| Reject defective parts | Quality gate |
| Remove showroom | Environment cleanup |

## Architecture

```text
Push / Pull Request / Manual dispatch
    |
    v
auto-build (hosted runner)
    Unit tests + 90% coverage gate
    Docker build -> archive + SHA-256 -> verify -> upload
    |
    | needs: auto-build (success required)
    v
auto-deploy (separate hosted runner)
    Download same-run artifact -> create kind cluster
    Verify checksum -> docker load -> kind load
    Apply namespace, Deployment and Service
    Wait for rollout -> HTTP 200 + healthy response
    Collect evidence -> delete cluster
```

The workflow runs on matching changes to main and auto-builds/** branches, pull requests targeting main, and manual dispatch. The deployment is a temporary test, not a persistent release. The existing Continuous Deployment workflow is separate and was not modified.

## Implementation Steps and Lessons Learned

| Step | Action performed | Lesson |
|---|---|---|
| 1 | Reviewed existing build and Continuous Deployment scripts | Reuse proven components. |
| 2 | Created auto-builds/auto-deployment branch | Isolate development from main. |
| 3 | Copied Deployment and Service manifests; set imagePullPolicy: Never | Use the preloaded application image rather than pulling it. |
| 4 | Created deploy.sh and validated it with bash -n | Automate repeatable operations and catch syntax errors early. |
| 5 | Added auto-deploy with needs: auto-build and updated path filters | A failed prerequisite prevents deployment. |
| 6 | Committed and pushed the four implementation files | Version automation alongside source. |
| 7 | Verified successful build, archive transfer, rollout and smoke test | Build success alone is insufficient. |
| 8 | Deliberately changed expected total from 30 to 999 | Prove that a quality gate actually blocks deployment. |
| 9 | Verified failure and skipped deployment; reverted the test change | Preserve an auditable failure and recovery history. |
| 10 | Verified recovery and all four PR checks | Confirm the corrected pipeline works. |
| 11 | Merged PR #6 and verified main workflow success | Demonstrate automatic deployment after integration. |
| 12 | Synchronized main and deleted merged branch references | Leave a clean repository. |

### Key commands and configuration

| Command or setting | Purpose |
|---|---|
| bash -n deploy.sh | Check shell syntax without executing deployment. |
| set -euo pipefail | Fail on command errors, unset variables and pipeline failures. |
| git rev-parse --short HEAD | Derive the build identifier from the checked-out commit. |
| sha256sum -c | Verify archive contents against the supplied checksum. |
| docker load --input | Restore the built image from the archive. |
| docker image inspect | Confirm the expected image tag exists locally. |
| kind create cluster --name dso-tap-auto-test --wait 120s | Create an isolated test cluster. |
| kind load docker-image | Load the image into the kind cluster. |
| kubectl config current-context | Guard against deployment to an unexpected context. |
| kubectl create namespace --dry-run=client -o yaml | Generate namespace configuration for apply. |
| kubectl apply | Apply the namespace and application manifests. |
| kubectl rollout status | Wait up to 180 seconds for successful rollout. |
| kubectl run | Launch a temporary in-cluster curl smoke-test pod. |
| kind delete cluster | Remove the temporary test environment. |
| git revert --no-edit b010c8f | Restore the correct test without rewriting history. |
| gh pr checks 6 --watch | Verify PR checks before merge. |
| git pull --ff-only | Synchronize local main without creating a local merge. |
| git branch -d | Safely remove the merged local branch. |

The artifact name includes the full workflow commit SHA, run ID and run attempt. Both jobs use the same run's checked-out revision. The deployment script checks the archive again before loading it. The application image is tagged dso-tap-auto-build:<short-commit>. The namespace is dso-tap-auto-deploy; the expected context is kind-dso-tap-auto-test. The Deployment has one replica, readiness and liveness probes on /health at port 8080, and a ClusterIP Service mapping port 80 to 8080. The smoke test requires HTTP 200 and a healthy JSON status. Evidence collection and cleanup use always(); evidence collection is best effort.

## Verified Execution Evidence

### Successful deployment

Run 46804932863 completed in 1m25s. Observed logs included 23 passing unit tests, archive checksum OK, successful artifact download, a second checksum verification, loaded image dso-tap-auto-build:971b51b, successful rollout, HTTP 200, and the response:

```json
{"status":"healthy"}
```

The application pod was 1/1 Running with zero restarts. The temporary cluster node was deleted.

### Negative test and recovery

Commit [b010c8f](https://github.com/winniechia/DSO-TAP/commit/b010c8f) deliberately changed one expected test result. Run 46805660418 failed in 19 seconds. Unit test reports were uploaded, while build, checksum and build artifact upload were skipped. The auto-deploy job was skipped with no executed steps.

Commit [da0de02](https://github.com/winniechia/DSO-TAP/commit/da0de02) reverted the change. Recovery run 46805914963 passed: auto-build 26s, auto-deploy 1m4s, including smoke-test execution within the deployment script and cleanup.

PR #6 passed all four push and pull-request checks. The main run 46808779980 reported success. The local repository was fast-forwarded from 91fb24e to 3854c8d. The final diff showed four intended files and 149 insertions, with no deletions. The working tree was clean and the feature branch was removed locally and remotely.

## Troubleshooting and Scope

The intentional test failure was caused by an incorrect expected result, not an infrastructure failure. Reverting the assertion restored the pipeline. A pip root-user warning appeared during the initial Docker build but did not prevent success.

The context guard, checksum verification and rollout timeout are implemented safeguards; deliberate wrong-context, corrupt-archive and rollout-failure tests were not performed. The checksum verifies integrity, not signature or provenance. The short commit tag is not a globally immutable digest, and runtime image ID equality was not independently verified. Unit tests cover the educational order module; the smoke test covers the deployed Flask application. No separate security scan was added to this workflow. The main run's overall success was verified without reviewing every detailed log line. No production deployment, persistent environment, new AWS resources or billing audit was performed. Local Kubernetes was not targeted; its health was not independently rechecked. PR checks were verified before merging, but no enforced branch protection was demonstrated in this lab.

## How to Explain It to an Evaluator

I extended an existing GitHub Actions build pipeline with a dependent deployment job. The pipeline tests the code, builds and verifies a Docker archive, transfers it to a separate runner and deploys that same build into an isolated Kubernetes test environment. It validates the rollout and application health, then removes the environment. I deliberately failed a unit test to prove that deployment was skipped, restored the test, and verified recovery, PR checks and automatic deployment from main.

## 30-Second Demo Summary

Open the workflow dashboard and show the successful initial run, the failed unit-test run with auto-deploy skipped, the successful recovery, and the main run. Open the initial deployment log to show the verified archive, successful rollout, HTTP 200 healthy response and cluster cleanup. Explain that no manual deployment command or rebuild is needed between the build and deployment jobs.

## Final Hands-on Checkpoint

| Verification | Result |
|---|---|
| Automated unit tests | PASS |
| Automated software build | PASS |
| Artifact integrity | PASS |
| Artifact transfer | PASS |
| Automatic Kubernetes environment creation | PASS |
| Automatic application deployment | PASS |
| Rollout verification | PASS |
| HTTP 200 health check | PASS |
| Failed-test deployment prevention | PASS |
| Recovery deployment | PASS |
| Automatic environment cleanup | PASS |
| PR checks (4/4) | PASS |
| Main pipeline | PASS |
| Local and remote branch cleanup | PASS |
| Clean working tree | PASS |
| Expected implementation diff | PASS |

**16/16 — PASS.** The requested test-environment deployment competency is demonstrated. This is not a claim of production readiness.
