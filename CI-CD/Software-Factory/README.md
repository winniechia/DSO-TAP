# Software Factory — Automated DevSecOps Pipeline

**Competency:** Demonstrate and document experience implementing a software factory.

**Lab date:** November 29–30, 2026  
**Result:** Hands-on implementation and verification passed.

## Quick Navigation & Live Evidence

[![Software Factory status](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

| Resource | Direct link |
|---|---|
| Technical documentation | [README.md](https://github.com/winniechia/DSO-TAP/blob/main/CI-CD/Software-Factory/README.md) |
| Software Factory pipeline and execution logs | [GitHub Actions dashboard](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml) |
| Published container images, tags and digests | [GitHub Container Registry](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory) |
| Pipeline source code | [software-factory.yml](../../.github/workflows/software-factory.yml) |
| Application source code | [app.py](app.py) |
| Automated tests | [test_app.py](test_app.py) |
| Container configuration | [Dockerfile](Dockerfile) |
| Documentation publication run | [Run 46542351772 — PASS](https://github.com/winniechia/DSO-TAP/actions/runs/46542351772) |

The status badge reflects the workflow's main-branch push status. Use the Actions dashboard for current runs and logs, and the registry for published image versions. Historical verification evidence is recorded in Section 6.

## 1. Third-Grade Analogy: The Automated Cookie Factory

Imagine a cookie factory where a new recipe starts an automated production line. Machines collect ingredients, bake cookies, inspect quality and safety, and package approved cookies. If an inspection fails, the cookies cannot enter the warehouse. Each approved package receives a label and a digital fingerprint so customers can retrieve the exact product. The warehouse key is returned after shipping.

A software factory does the same thing with source code: it builds, tests, scans, packages, and publishes software through repeatable automation.

| Cookie factory | Technical term |
|---|---|
| Factory | Software factory |
| Recipe | Source code |
| Recipe book | GitHub repository |
| Submit recipe | Git push |
| Assembly line | GitHub Actions workflow |
| Ingredients | Dependencies |
| Oven | Docker build |
| Quality inspector | pytest |
| Safety inspector | Trivy |
| Inspection gate | Quality gate |
| Packaged cookies | Container image |
| Approved product | Verified artifact |
| Warehouse | GitHub Container Registry (GHCR) |
| Product label | Image tag |
| Digital fingerprint | SHA-256 digest |
| Warehouse key | Authentication token |
| Return the key | Docker logout |
| Taste test | Runtime smoke test |

## 2. Architecture and Scope

```text
Developer -> Git commit/push -> GitHub repository
                                  |
                         GitHub-hosted runner
                                  |
                    Install dependencies / pip check
                                  |
                            pytest quality gate
                                  |
                              Docker build
                                  |
                              Docker save
                                  |
                         Trivy security quality gate
                                  |
                         Upload verified image TAR
                                  |
                       Separate publish job (main push)
                                  |
                     Download artifact -> Docker load
                                  |
                       GHCR login -> push -> logout
                                  |
                       Manual pull by registry digest
                                  |
                       Local container -> HTTP 200
```

The publish job loads the scanned image instead of rebuilding it: build once, promote the same artifact. Pull requests targeting main and manual dispatches run the build/test/scan job; publishing is restricted to pushes to main. The workflow has path filters for the factory directory and workflow file. Only the publishing job receives package write permission. The public repository uses GitHub-hosted runners, not a self-hosted runner attached to the local computer.

## 3. Environment and Source Layout

- Windows with Ubuntu WSL2; native Linux clone at ~/DSO-TAP.
- Local Python 3.14.4; hosted Python 3.14.10 in the original run.
- Docker Desktop 4.79.0, Docker Engine 29.5.3.
- Flask 3.1.3, Gunicorn 27.0.1, pytest 9.2.0.
- Final base: python:3.14-alpine (Alpine 3.24.4 at scan time).
- Existing kind cluster dso-tap, Kubernetes v1.32.2, preserved.
- No AWS resources provisioned.

| File | Purpose |
|---|---|
| [app.py](app.py) | JSON application and health endpoint |
| [test_app.py](test_app.py) | Three automated tests |
| [requirements.txt](requirements.txt) | Pinned direct runtime dependencies |
| [requirements-dev.txt](requirements-dev.txt) | Runtime dependencies plus pytest |
| [Dockerfile](Dockerfile) | Non-root runtime image and health check |
| [.dockerignore](.dockerignore) | Excludes unnecessary build context |
| [.gitignore](.gitignore) | Excludes virtual environment, caches and environment files |
| [software-factory.yml](../../.github/workflows/software-factory.yml) | Automated build, test, scan and publish |

## 4. Steps Taken and Lessons Learned

### 4.1 Prepare the repository and isolate identity

The original Windows-mounted directory was not a Git repository. It was preserved, and the repository was cloned into the Linux home directory.

```bash
git clone https://github.com/winniechia/DSO-TAP.git ~/DSO-TAP
git -C ~/DSO-TAP status
git -C ~/DSO-TAP remote -v
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh auth login --hostname github.com --git-protocol https --web
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh repo view winniechia/DSO-TAP --json nameWithOwner,viewerPermission,isPrivate
git -C ~/DSO-TAP config --local credential.helper ''
git -C ~/DSO-TAP config --local --add credential.helper '!GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh auth git-credential'
git -C ~/DSO-TAP config --local user.name winniechia
git -C ~/DSO-TAP var GIT_AUTHOR_IDENT
git -C ~/DSO-TAP push --dry-run origin main
```

The separate CLI configuration preserved the existing GitHub account configuration. Device authentication was completed manually in a Windows browser because WSL lacked a browser launcher. Repository administration permission and the credential username were verified. A repository-local GitHub noreply email was configured and author identity verified. No tokens or device codes are recorded here.

**Lesson:** Git authentication controls access; Git author metadata controls commit attribution. They are separate concerns.

### 4.2 Develop and test the application

```bash
mkdir -p ~/DSO-TAP/CI-CD/Software-Factory
cd ~/DSO-TAP/CI-CD/Software-Factory
sudo apt install python3.14-venv
python3 -m venv .venv
source .venv/bin/activate
which python pip
python -m pip install Flask pytest
python -m pip check
python -m pytest -v
python -m pip install gunicorn
python -m gunicorn --check-config app:app
```

The venv package installation resolved an initial ensurepip failure. Runtime and development requirements were separated. The local test run passed all three tests: root endpoint response, health endpoint response, and invalid endpoint HTTP 404. Gunicorn configuration check returned no output; its exit code was not separately recorded.

**Lesson:** Isolate dependencies and make functional tests repeatable before packaging.

### 4.3 Build and verify the container

The initial Dockerfile used python:3.14-slim, Gunicorn with two workers, a health check, and a dedicated runtime user with UID/GID 10001. The build context excluded development tools and caches.

```bash
docker build -t dso-tap-software-factory:1.0.0 .
docker run -d --name dso-tap-software-factory -p 127.0.0.1:8086:8080 dso-tap-software-factory:1.0.0
docker ps -a --filter name=dso-tap-software-factory
curl -i http://127.0.0.1:8086/
docker exec dso-tap-software-factory id
```

The container was healthy, returned HTTP 200, and ran as UID/GID 10001. pytest was absent from the runtime.

**Lesson:** Separate development and runtime dependencies, use non-root execution, and expose local test ports only on loopback.

### 4.4 Scan and remediate security findings

Trivy was not installed locally, so a containerized scanner was used. Streaming docker save directly into Trivy through /dev/stdin failed with archive-reading errors. A regular TAR file resolved the problem; a named cache volume avoided repeated database downloads.

```bash
docker save -o /tmp/dso-tap-software-factory.tar dso-tap-software-factory:1.0.0
docker run --rm -v /tmp/dso-tap-software-factory.tar:/scan/image.tar:ro -v dso-tap-trivy-cache:/root/.cache/trivy aquasec/trivy:latest image --input /scan/image.tar --scanners vuln --severity HIGH,CRITICAL --exit-code 1
docker exec dso-tap-software-factory python -m pip debug
```

| Image revision | Observed findings | Action |
|---|---|---|
| 1.0.0 | Five HIGH and zero CRITICAL findings in the supplied Python section; full OS count not recorded | Investigate pip vendored packages |
| 1.0.1 | Zero selected Python findings; 54 HIGH and zero CRITICAL Debian OS findings | Replace Debian slim base with Alpine |
| 1.0.2 | Zero HIGH/CRITICAL findings across 30 OS and eight Python packages; exit code 0 | Accept scan gate and retest runtime |

The initial Python findings involved msgpack, setuptools and urllib3. Their reported versions matched pip's vendored versions shown by pip debug; independent package lookups did not find them. Removing pip after installing runtime dependencies eliminated the reported Python findings. The Debian OS findings remained, so the base image was changed to Alpine, with addgroup/adduser replacing Debian account-management commands.

```bash
docker build -t dso-tap-software-factory:1.0.1 .
docker build -t dso-tap-software-factory:1.0.2 .
docker save -o /tmp/dso-tap-software-factory-1.0.2.tar dso-tap-software-factory:1.0.2
docker run --rm -v /tmp/dso-tap-software-factory-1.0.2.tar:/scan/image.tar:ro -v dso-tap-trivy-cache:/root/.cache/trivy aquasec/trivy:latest image --input /scan/image.tar --scanners vuln --severity HIGH,CRITICAL --exit-code 1
printf 'Trivy exit code: %s\n' "$?"
```

The final image was started after removing the earlier test container. It returned HTTP 200, was healthy, ran as UID/GID 10001, and had neither pip nor pytest importable. The application version remained 1.0.0; the local image tags represented packaging revisions.

**Lesson:** Investigate the source of findings, remediate rather than suppress them, and retest after changing the runtime base. A zero-finding scan is not proof of absolute security.

### 4.5 Automate the factory

The workflow was created under .github/workflows/software-factory.yml. The first job installs dependencies, checks dependency consistency, runs pytest, builds a commit-tagged image, exports it, scans it with a digest-pinned Trivy image and uploads the verified TAR for one day. The second job downloads and loads the same artifact, authenticates with the workflow token, and publishes to GHCR.

```bash
git -C ~/DSO-TAP add .github/workflows/software-factory.yml CI-CD/Software-Factory/
git -C ~/DSO-TAP diff --cached --stat
git -C ~/DSO-TAP commit -m "Implement automated DevSecOps software factory"
git -C ~/DSO-TAP push origin main
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run list --repo winniechia/DSO-TAP --workflow software-factory.yml --limit 5
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run watch 46522116937 --repo winniechia/DSO-TAP --exit-status
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run view 46522116937 --repo winniechia/DSO-TAP
```

The initial commit added eight files and 201 lines. Both jobs passed. The artifact download log confirmed the expected and actual archive SHA-256 matched. The registry manifest digest matched the build's manifest-list digest.

**Lesson:** Separate verification and publishing permissions; use job dependencies and failure exit codes to prevent unapproved images from reaching the registry.

### 4.6 Verify the published product

The GHCR package API initially returned HTTP 403 because the local CLI token lacked read:packages. Refreshing the CLI scope resolved the issue. The package was verified public; its visibility was not changed.

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh auth refresh --hostname github.com --scopes read:packages
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api /users/winniechia/packages/container/dso-tap-software-factory --jq '{name,package_type,visibility,html_url}'
docker pull ghcr.io/winniechia/dso-tap-software-factory@sha256:9a5b34ee6fe18df83b70e45d9678c36bf4220370c57be74293bc582beb7b7363
docker run -d --name dso-tap-factory-published -p 127.0.0.1:8087:8080 ghcr.io/winniechia/dso-tap-software-factory@sha256:9a5b34ee6fe18df83b70e45d9678c36bf4220370c57be74293bc582beb7b7363
docker ps -a --filter name=dso-tap-factory-published
curl -i http://127.0.0.1:8087/
```

Observed HTTP 200 from Gunicorn and a healthy container. Response:

```json
{"application":"DSO-TAP Software Factory","message":"Hello from Software Factory!","version":"1.0.0"}
```

**Lesson:** A commit tag helps trace source history; a digest identifies the exact published content.

### 4.7 Maintain the pipeline

The first run reported Node.js 20 action deprecation warnings. Release versions and action metadata were checked with the GitHub CLI before upgrading:

| Action | Original | Updated |
|---|---|---|
| checkout | v4 | v7.0.1 |
| setup-python | v5 | v7.1.0 |
| upload-artifact | v4 | v7.0.2 |
| download-artifact | v4 | v8.0.2 |

All four updated action metadata files declared node24. An always() cleanup step was added to run docker logout ghcr.io.

```bash
git -C ~/DSO-TAP commit -m "Upgrade GitHub Actions to Node.js 24 and add GHCR credential cleanup" -- .github/workflows/software-factory.yml
git -C ~/DSO-TAP push origin main
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run view 46538904735 --repo winniechia/DSO-TAP
```

The updated run passed all three tests, dependency check, strict security scan and publishing. The log confirmed removal of GHCR login credentials. The earlier Node.js 20 warning was absent from the retrieved logs; a Buffer() deprecation warning remained.

**Lesson:** Maintain automation dependencies and clean up credentials, even when the pipeline itself already works.

### 4.8 Clean up and preserve the environment

```bash
docker stop dso-tap-software-factory dso-tap-factory-published
docker rm dso-tap-software-factory dso-tap-factory-published
rm -f /tmp/dso-tap-software-factory.tar /tmp/dso-tap-software-factory-1.0.1.tar /tmp/dso-tap-software-factory-1.0.2.tar
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
kubectl --context kind-dso-tap get nodes
kubectl --context kind-dso-tap get deployment dso-tap-nginx -n default
git -C ~/DSO-TAP status
```

Both test containers were removed, temporary archive cleanup returned no errors, existing containers were preserved, the kind node was Ready, the original Nginx deployment was 1/1 available, and the local Git tree was clean and synchronized before documentation publication. Images, registry package, Trivy cache and venv were retained for later competencies. No global Docker prune was performed.

## 5. Problems Encountered and Root Causes

| Problem | Root cause or observed explanation | Resolution |
|---|---|---|
| Git repository not found | Original directory lacked .git | Clone to Linux home |
| Wrong GitHub account | Existing CLI configuration used another account | Isolated GH_CONFIG_DIR |
| Browser login failure | Missing WSL browser launcher; an earlier attempt was interrupted | Manual device authentication while CLI remained running |
| Wrong commit author | Inherited global Git identity | Repository-local author settings |
| venv failure | Missing ensurepip support | Install python3.14-venv |
| Trivy not found | No local scanner executable | Containerized scanner |
| Archive scan failure | Stream archive could not be read correctly; nonseekable input was suspected | Regular TAR file |
| Python findings | Versions matched pip vendored dependencies | Remove runtime pip |
| OS findings | Debian base image packages | Alpine base and runtime retest |
| GHCR API 403 | Missing read:packages scope | Refresh CLI authorization |
| Node.js 20 warning | Older Actions versions | Upgrade to Node.js 24 actions |
| Registry credential residue | Docker login stores credentials during job | Always-run logout |

An accidental attempt to execute a Dockerfile RUN instruction in the shell produced a command-not-found error. The Dockerfile was inspected and the actual Docker build completed successfully. This reinforced the distinction between Dockerfile instructions and shell commands.

## 6. Verified Evidence

| Check | Result |
|---|---|
| Local pytest | 3/3 passed |
| Hosted pytest | 3/3 passed in both runs |
| Hosted dependency check | No broken requirements |
| Final local and hosted scan | 0 HIGH / 0 CRITICAL detected |
| Scan scope | 30 Alpine OS packages; eight Python packages |
| Final local runtime | Healthy; HTTP 200; UID/GID 10001; pip and pytest absent |
| Original published image | Pulled by digest; healthy; HTTP 200 |
| GHCR package visibility | Public |
| Updated pipeline logout | Removing login credentials for ghcr.io |
| Existing kind node | Ready, v1.32.2 |
| Existing Nginx deployment | 1/1 available |
| Local Git tree before documentation | Clean and synchronized |

| Run | Commit | Duration | Result |
|---|---|---|---|
| [46522116937](https://github.com/winniechia/DSO-TAP/actions/runs/46522116937) | 4aabae7a31564a441a8816fc521747dfe8316b3b | 65 seconds | PASS |
| [46538904735](https://github.com/winniechia/DSO-TAP/actions/runs/46538904735) | bcb435ffd35edf05e783fbe32d7f20355d981040 | 51 seconds | PASS |
| [46542351772](https://github.com/winniechia/DSO-TAP/actions/runs/46542351772) | 50cd5399358af897034b4ef7fd696240d39970a8 | 65 seconds | PASS |

Registry: [dso-tap-software-factory](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory)

- Original registry digest: sha256:9a5b34ee6fe18df83b70e45d9678c36bf4220370c57be74293bc582beb7b7363
- Updated registry digest: sha256:2d879527adfa00e1d62f2853e72d6786008377661296b1be2bb563d8bd57a39f
- Original artifact ID: 15426519873; size 20,225,420 bytes; archive SHA-256 8ae73ebaccc52c07b29b8e1db1493daff3a7280204a775a962d88f327c075765 (expected and actual matched).
- Updated artifact ID: 15435169604; size 20,225,619 bytes; expected archive SHA-256 be027b8cfb10fd4c21b7395c9694bb89864bbca1f289ea0c9240a0dbf9b7ee17. The filtered log did not separately show its actual checksum.
- Artifacts have one-day retention; historical downloads may expire. Run durations are observations, not a performance benchmark.

## 7. How to Explain It to an Evaluator

I implemented an automated DevSecOps software factory using GitHub Actions, Python, Docker, Trivy and GitHub Container Registry. The pipeline tests the application, builds a container image, scans it and publishes the same verified artifact only after its quality gates pass. I resolved authentication, dependency, container security and pipeline compatibility issues. I demonstrated traceability by pulling the original published image using its immutable SHA-256 digest and successfully running it locally. This factory provides a reusable foundation for subsequent CI, Continuous Delivery, Continuous Deployment and GitOps competencies.

### 30-Second Demo Summary

I built a software factory that turns a Git push into a tested, security-scanned container image in GHCR. Three automated tests passed, and the final scans detected zero HIGH or CRITICAL findings. The publish job reused the scanned image rather than rebuilding it. I pulled the original published image by digest and verified HTTP 200 locally. I also upgraded the pipeline actions, verified credential cleanup and preserved the existing Kubernetes environment.

## 8. Known Limitations and Design Decisions

- Zero findings apply only to the selected vulnerability severities, detected packages and scan-time database. Trivy warned about third-party SBOM accuracy and vendor severity selection.
- The scanner is digest-pinned in the workflow, but the Alpine base uses a mutable tag. Direct Python dependencies are pinned; transitive dependencies are not fully locked.
- Actions use explicit release tags rather than full immutable commit SHAs.
- Removing pip from the runtime filesystem does not prove its bytes are absent from all image layers or bundled wheels.
- The workflow does not yet run a container smoke test on the hosted runner. The original published digest was tested locally; the updated digest was published but not independently run locally.
- The failure behavior is configured through test and scan exit codes and job dependencies. Local security failures were observed, but no intentionally failing hosted run was demonstrated.
- Pull-request and manual-dispatch triggers are configured but were not exercised in this competency.
- No independent SBOM generation, image signing, load testing or automated deployment was implemented.
- Buffer() deprecation remains in artifact download. Logout reduces credential residue but does not encrypt credentials while logged in.
- Existing Nginx availability and database container status were checked, not their application-level connectivity.
- Flask, Gunicorn, Alpine, GitHub-hosted runners and GHCR were selected for this small reusable lab. No AWS resources were created; no billing audit was performed.
- Documentation changes under the factory path can trigger another workflow run and publish a new commit-tagged image.

## 9. Competency Checkpoint

The hands-on software factory implementation, local and hosted verification, security remediation, original published-image smoke test, pipeline maintenance and scoped cleanup passed. The evidence supports software factory implementation, not a claim that the subsequent CI/CD and GitOps competencies are already complete.
