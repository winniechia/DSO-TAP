# Auto Builds

**Competency:** Demonstrate the ability to create and run automated builds for a small development team.

**Hands-on result:** PASS — December 1, 2026 (Pacific time). The lab demonstrated centralized builds, automatic and manual triggers, artifact distribution, integrity verification, failure detection, recovery, and targeted cleanup.

## Quick Navigation & Live Evidence

[![Auto Builds — main push](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml)

| Resource | Link |
|---|---|
| Workflow dashboard | [Auto Builds](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml) |
| Workflow configuration | [auto-builds.yml](../../.github/workflows/auto-builds.yml) |
| Shared build script | [build.sh](build.sh) |
| Application source | [app.py](../Software-Factory/app.py) |
| Container configuration | [Dockerfile](../Software-Factory/Dockerfile) |
| Existing application tests | [test_app.py](../Software-Factory/test_app.py) — not executed by this dedicated workflow |
| Review and merge | [PR #4](https://github.com/winniechia/DSO-TAP/pull/4) |
| Initial configuration | [d52c4bc](https://github.com/winniechia/DSO-TAP/commit/d52c4bc5cb817be987452314fbedba82fd7451d3) |
| Main integration | [60fc6aa](https://github.com/winniechia/DSO-TAP/commit/60fc6aa) |
| Download evidence | [Manual build run](https://github.com/winniechia/DSO-TAP/actions/runs/46774721132) |
| Failure and recovery | [Failed run](https://github.com/winniechia/DSO-TAP/actions/runs/46787918879) / [Recovered run](https://github.com/winniechia/DSO-TAP/actions/runs/46788177652) |
| Container registry | N/A — this workflow distributes TAR artifacts, not registry images |
| Deployment dashboard | N/A — no deployment performed |

The badge represents the current main-branch push workflow status, not the historical failure exercise or a deployment health check. Artifacts are configured to expire after one day; run records are the primary historical evidence, subject to GitHub retention.

## Third-Grade Analogy: A Shared Toy Factory

Imagine three children designing toys. Rather than buying machines for their own homes, they share a factory. Whenever a child submits a design, the factory follows a common instruction sheet, builds the toy, packages it, and labels the package with the design version and production batch. Another child can collect the package without manufacturing the toy again. If the materials are missing, the factory stops and does not ship an unfinished product. Once the design is corrected, production resumes.

| Technical term | Toy factory analogy |
|---|---|
| Repository | Shared design library |
| Developer | Toy designer |
| Feature branch | Separate design workspace |
| Git push | Submit a design |
| Pull request | Request a design review |
| GitHub Actions | Factory automation controller |
| Workflow YAML | Factory operating rules |
| Hosted runner | Factory production machine |
| Build script | Manufacturing steps |
| Dockerfile | Product assembly instructions |
| Docker image | Finished standardized product |
| Build artifact | Packaged product ready for collection |
| SHA-256 checksum | Package integrity fingerprint |
| Commit SHA | Design version identifier |
| Run ID | Production batch number |
| Run attempt | Attempt number for a batch |
| Manual dispatch | Start-production button |
| Exit code | Machine success or failure signal |
| Git revert | Correct a design while retaining history |
| Artifact retention | Warehouse storage period |

The three children are an analogy. The actual lab used one account to simulate team activities.

## Architecture and Scope

```text
Feature push / Pull request / Main push / Manual dispatch
                         |
                    GitHub Actions
                         |
                 GitHub-hosted runner
                         |
              Checkout + Bash syntax check
                         |
                 Shared Docker build
                         |
                Docker image TAR export
                         |
               SHA-256 creation and check
                         |
                   Artifact upload
                         |
                Developer download
                         |
                 Local checksum check
```

The existing Software Factory application and Dockerfile are reused. The dedicated Auto Builds workflow does not replace the existing test, vulnerability scan, registry publication, or deployment pipeline. No self-hosted runner, AWS resource, Kubernetes deployment, or LFM resource was created or operated for this exercise.

## Implementation

### Shared build script

The Bash script uses strict mode (`set -euo pipefail`), resolves the repository root from the current Git working directory, and selects `CI-CD/Software-Factory` as its build context. It derives a short commit identifier from HEAD, tags the image as `dso-tap-auto-build:<short-sha>`, and uses `BUILD_OUTPUT_DIR` or the default `/tmp/dso-tap-auto-builds`.

It executes Docker Build, exports the image using Docker Save, and creates a SHA-256 checksum file. The final implementation changes into the output directory before generating the checksum so that the checksum references a relative filename and remains usable after downloading.

### Workflow configuration

The workflow runs on `ubuntu-latest` with a ten-minute job timeout and read-only repository contents permission. It uses checkout v7.0.1 and upload-artifact v7.0.2. The runner validates Bash syntax, executes the shared script with an output directory under runner.temp, verifies the checksum, and uploads the output directory. Missing upload files are treated as an error.

| Trigger | Configuration |
|---|---|
| Push | main and auto-builds/** |
| Pull request | Target main |
| Manual | workflow_dispatch |
| Push/PR path filters | CI-CD/Auto-Builds/**, CI-CD/Software-Factory/**, and the dedicated workflow file |

The uploaded artifact name includes the full GitHub SHA, run ID, and run attempt. A pull request checkout can represent a synthetic merge commit rather than the contributor's head commit. The archive itself uses the checked-out short HEAD identifier. Hosted runs use separate runner environments and uniquely named artifacts; actual simultaneous execution was not measured.

## Steps Taken and Actual Results

### 1. Prepare and test locally

- Confirmed a clean main branch and the existing Software Factory workflow.
- Created auto-builds/team-setup and the dedicated build directory.
- Created build.sh and validated its syntax with bash -n.
- Ran the script locally and built dso-tap-auto-build:bb996b2.
- Verified the local archive checksum: auto-build-bb996b2.tar: OK.
- Changed the checksum generation to use a relative filename for portability.
- Created auto-builds.yml, staged only the two new files, and committed d52c4bc (75 inserted lines).

The initial local script was not yet committed; its short identifier represented the source HEAD, not every build input.

### 2. Demonstrate automated and on-demand builds

Pushed the setup branch, confirmed the first hosted build, and inspected its artifact listing. Created PR #4 targeting main. Both push and pull request checks passed. Merged the PR without adding a branch protection rule. The merge triggered a main build, and a manual workflow dispatch triggered another build without a new commit.

| Event | Run | Duration | Result |
|---|---|---:|---|
| Feature push | [46774024718](https://github.com/winniechia/DSO-TAP/actions/runs/46774024718) | 23s | Success |
| Pull request | [46774425929](https://github.com/winniechia/DSO-TAP/actions/runs/46774425929) | 18s | Success |
| Main push | [46774582673](https://github.com/winniechia/DSO-TAP/actions/runs/46774582673) | 19s | Success |
| Manual dispatch | [46774721132](https://github.com/winniechia/DSO-TAP/actions/runs/46774721132) | 26s | Success |
| Intentional failure | [46787918879](https://github.com/winniechia/DSO-TAP/actions/runs/46787918879) | 11s | Expected failure |
| Recovery | [46788177652](https://github.com/winniechia/DSO-TAP/actions/runs/46788177652) | 21s | Success |

These are workflow elapsed times from the run list, not individual job durations. The first and recovery build jobs each took 18 seconds; the PR job took 15 seconds.

The first artifact was listed as:

```text
auto-build-d52c4bc5cb817be987452314fbedba82fd7451d3-46774024718-1
```

### 3. Distribute and verify the artifact

Downloaded the manual run artifact into /tmp/dso-tap-auto-build-download and verified its relative checksum using find and sha256sum.

```text
auto-build-60fc6aa.tar: OK
```

This demonstrates that a team member can retrieve the centralized build output and check its integrity without rebuilding. The downloaded image was not loaded or executed.

### 4. Detect and recover from a failed build

Created auto-builds/failure-demo from origin/main. The first attempt to edit build.sh failed because the local remote-tracking reference was stale. Fetched origin and fast-forwarded the branch from bb996b2 to 60fc6aa before retrying.

Changed SOURCE_DIR to a nonexistent directory and committed c89b66c. Pushed only the isolated branch. The hosted build failed as intended:

```text
ERROR: failed to build: unable to prepare context:
path "/home/runner/work/DSO-TAP/DSO-TAP/CI-CD/Nonexistent-Build-Source" not found
Process completed with exit code 1.
```

| Step | Actual conclusion |
|---|---|
| Checkout source code | Success |
| Validate build script | Success |
| Build application | Failure |
| Verify artifact integrity | Skipped |
| Upload build artifacts | Skipped |
| Post Checkout / Complete job | Success |

The syntax check could not detect the invalid directory; the Docker build detected it at execution time. The upload step was skipped, rather than publishing a failed build.

Reverted c89b66c with git revert --no-edit, producing 5dfbfd1, and pushed the corrected branch. Recovery run 46788177652 succeeded and listed:

```text
auto-build-5dfbfd1a78ea2dd0f77d3bd4d0aaa65522ed8144-46788177652-1
```

The recovery artifact was listed but not independently downloaded or executed. Neither failure exercise commit was merged into main.

## Command Reference

Commands below are the principal operations used in the lab. Run Git-dependent commands from the repository checkout. The isolated GitHub CLI configuration preserves the separate account used for other projects.

| Command | Purpose |
|---|---|
| git status --short --branch | Inspect branch and working tree |
| git switch -c auto-builds/team-setup | Create a feature branch |
| bash -n CI-CD/Auto-Builds/build.sh | Check script syntax |
| bash CI-CD/Auto-Builds/build.sh | Execute local build |
| docker build | Build image from shared context |
| docker save | Export image archive |
| sha256sum -c | Compare archive with recorded checksum |
| git add / git commit | Record build configuration |
| git push -u origin auto-builds/team-setup | Trigger hosted feature build |
| gh run list | Inspect workflow results |
| gh run view | Inspect job and artifact evidence |
| gh pr create | Submit a review request |
| gh pr checks 4 --watch | Observe PR checks |
| gh pr merge 4 --merge | Merge verified changes |
| gh workflow run auto-builds.yml --ref main | Request an on-demand build |
| gh run download 46774721132 | Retrieve manual build artifact |
| git fetch origin | Refresh remote-tracking references |
| git merge --ff-only origin/main | Update branch without a merge commit |
| gh run view 46787918879 --log-failed | Inspect failure cause |
| git revert --no-edit c89b66c | Reverse the intentional error |
| git pull --ff-only origin main | Synchronize local main |

For GitHub CLI commands in this environment, use the prefix `GH_CONFIG_DIR="$HOME/.config/gh-dso-tap"` and the repository option `--repo winniechia/DSO-TAP` where applicable.

## Problems Encountered and Lessons Learned

**Stale remote reference:** After merging PR #4 on GitHub, the local origin/main still pointed to bb996b2. Creating the next branch from that reference omitted the new build files. The sed command reported that build.sh did not exist and made no change. Git fetch followed by a fast-forward merge resolved the problem. Refresh remote references before creating branches after remote merges.

**Intentional configuration failure:** A valid Bash script can still contain an invalid build context. Docker returned exit code 1, and the workflow skipped checksum verification and upload. Restoring the configuration with Git Revert produced a successful new build while retaining the history during the exercise.

**Portable artifacts:** Relative checksum filenames allow verification after download to a different directory. A checksum detects mismatch against the recorded value; it does not establish authenticity or replace vulnerability scanning.

**Traceability:** Commit, run, and attempt identifiers help distinguish build outputs. They do not prove bit-for-bit reproducibility.

**Shared team workflow:** Centralized build instructions reduce developer-specific configuration differences. Feature branches and hosted runners isolate work, while PR checks provide review visibility. A required-check policy would be needed to enforce successful builds before merging.

## Cleanup and Final Hands-on Checkpoint

- Switched to main and fast-forwarded to 60fc6aa.
- Deleted both temporary remote branches using git push origin --delete.
- Deleted both temporary local branches using git branch -D. The failure branch was intentionally not merged.
- Removed the two designated temporary artifact directories; the command completed without a reported error.
- Removed dso-tap-auto-build:bb996b2; Docker reported untagging and image deletion.
- Verified clean main, matching local remote-tracking state, and only main plus its remote references.
- Verified no diff in .github/workflows/software-factory.yml between bb996b2 and the final hands-on HEAD.

No global Docker prune was used. Hosted artifacts were left to expire under the configured retention policy. Docker build cache was not audited or removed. Failure branch commits may become unreachable after branch deletion; the run records are the principal retained evidence.

## Relationship to Other CI/CD Competencies

| Competency | Primary responsibility |
|---|---|
| Auto Builds | Automated creation and distribution of build outputs |
| Software Factory | Integrated build, test, scan, and publication |
| Continuous Integration | Integrate and validate code changes |
| Continuous Delivery | Prepare verified releases for approved deployment |
| Continuous Deployment | Automatically deploy verified changes |
| GitOps | Reconcile deployed state with Git desired state |

## How to Explain It to an Evaluator

I created a centralized automated build system for a simulated small development team using GitHub Actions, Bash, and Docker. Feature pushes, pull requests, main pushes, and manual requests all produced successful builds. The workflow packages the image and records its checksum, and I independently downloaded and verified a build artifact. I introduced an invalid build context on an isolated branch, confirmed that the workflow failed and skipped artifact upload, then reverted the change and demonstrated successful recovery. The existing Software Factory workflow remained unchanged.

## 30-Second Demo

Open the workflow dashboard and show the successful push, pull request, main, and manual runs. Open the manual run and explain the verified downloadable archive. Show the intentional failure log and skipped upload, followed by the successful recovery run. Point to build.sh and auto-builds.yml as the shared team configuration.

## Limitations and Design Decisions

- One account simulated team activities; actual multi-user collaboration and overlapping execution were not demonstrated.
- PR checks passed, but no required-check branch protection was added.
- The dedicated workflow does not run unit tests, vulnerability scans, signing, registry publication, or deployment. These responsibilities remain separate from this build demonstration.
- The script assumes execution inside a Git checkout. Repeated local builds of the same short SHA can overwrite local output files.
- Mutable base image and action tags and unpinned transitive dependencies limit reproducibility; identical image digests were not tested.
- The one-day artifact retention is a lab design choice, not a universal team policy.
- No AWS resources were provisioned; no independent billing audit was performed.
- Kubernetes and LFM were not operated; no independent post-lab health check was performed.
- The CI-CD/Auto-Builds placement was selected for this lab and approved with the documentation review. The previously completed five CI/CD competencies remain separate.
- README changes match the workflow path filter and can trigger another main build. That documentation-triggered run is not part of the six historical hands-on runs above.

**Hands-on checkpoint:** PASS. No unresolved hands-on blocker. Documentation review was approved before publication; final publication verification and competency closure are separate checkpoints.
