# Continuous Integration

**Lab date:** November 30, 2026 (Pacific Time)  
**Hands-on result:** PASS (25/25)  
**Environment:** Ubuntu WSL2, GitHub-hosted Actions runners, existing Software Factory application.

## Quick Navigation & Live Evidence

[![Main push workflow status](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

The dynamic badge represents the main-branch push workflow, not the historical PR result.

| Resource | Evidence |
|---|---|
| Related competency | [Software Factory](../Software-Factory/README.md) |
| Workflow dashboard | [GitHub Actions](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml) |
| Source | [app.py](../Software-Factory/app.py) |
| Tests | [test_app.py](../Software-Factory/test_app.py) |
| Container configuration | [Dockerfile](../Software-Factory/Dockerfile) |
| Workflow configuration | [software-factory.yml](../../.github/workflows/software-factory.yml) |
| Pull request | [PR #1](https://github.com/winniechia/DSO-TAP/pull/1) |
| Failed CI | [Run 46548433237](https://github.com/winniechia/DSO-TAP/actions/runs/46548433237) |
| Recovered CI | [Run 46550373731](https://github.com/winniechia/DSO-TAP/actions/runs/46550373731) |
| Main pipeline | [Run 46555808950](https://github.com/winniechia/DSO-TAP/actions/runs/46555808950) |
| Registry | [GHCR package](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory) |
| Regression | [8824482](https://github.com/winniechia/DSO-TAP/commit/8824482) |
| Correction | [e780a2a](https://github.com/winniechia/DSO-TAP/commit/e780a2a) |
| Test improvement | [7fda604](https://github.com/winniechia/DSO-TAP/commit/7fda604) |
| Merge | [2f3a8cc](https://github.com/winniechia/DSO-TAP/commit/2f3a8cc) |
| Deployment dashboard | N/A: no deployment performed |

## Third-Grade Analogy: The Cookie Factory Quality Inspector

Imagine a cookie factory where workers propose new recipes. A quality inspector automatically checks each proposed recipe. We deliberately make a bad cookie, and the inspector turns on a red light. A safety gate prevents the recipe from entering the production line. We correct the recipe and add another useful inspection. Once the inspector turns on the green light, the gate allows the recipe into the production line. The factory packages the approved cookies and sends them to the warehouse.

CI is the automated inspection process that validates changes before integration. The branch ruleset is the gate that enforces the inspection result.

| Cookie factory | Technical term |
|---|---|
| Official recipe | Main branch |
| Experimental recipe | Feature branch |
| Recipe revision | Git commit |
| Request to approve a recipe | Pull request |
| Automatic inspector | GitHub Actions |
| Inspection checklist | Automated tests |
| Defective cookie | Regression |
| Red light | Failed CI check |
| Green light | Successful CI check |
| Safety gate | Branch ruleset |
| Condition for opening the gate | Required status check |
| Safety inspection | Trivy scan |
| Inspect only changed recipes | Path filter |
| Accept recipe | Merge |
| Packaged cookies | Container image |
| Warehouse | GHCR |

## Objective and Architecture

Demonstrate automated regression detection, PR validation, required status enforcement, recovery, protected integration, and main-branch artifact publication. Reuse the existing Software Factory workflow rather than create a redundant pipeline.

```text
Feature branch -> Pull request -> Tests -> Build -> Security scan
                                     | failure
                                     v
                                  BLOCKED
                                     |
                             Fix + improve tests
                                     v
                            Successful required check
                                     v
                              Protected merge
                                     v
                     Main push -> Build/test/scan -> GHCR
```

The workflow uses GitHub-hosted runners, Python, pytest, Docker, and Trivy. Its PR and main push triggers monitor the Software Factory directory and workflow file. The publish job depends on build-test-scan and runs only on a main push. The scanned image is transferred as an artifact, not rebuilt by the publishing job.

## Steps Taken and Verification

Commands below are historical lab commands, not instructions to repeat against main. The intentional regression was isolated on a feature branch. All gh commands used the separate DSO-TAP CLI configuration.

### 1. Establish baseline and introduce a controlled regression

```bash
git -C ~/DSO-TAP status
git -C ~/DSO-TAP switch -c ci/quality-gate-demo
cat ~/DSO-TAP/CI-CD/Software-Factory/test_app.py
sed -i 's/return jsonify(status="healthy"), 200/return jsonify(status="healthy"), 500/' ~/DSO-TAP/CI-CD/Software-Factory/app.py
git -C ~/DSO-TAP diff -- CI-CD/Software-Factory/app.py
~/DSO-TAP/CI-CD/Software-Factory/.venv/bin/python -m pytest ~/DSO-TAP/CI-CD/Software-Factory/test_app.py -v
```

The initial working tree was clean. The diff showed only HTTP 200 changing to HTTP 500. Local Python 3.14.4 and pytest 9.2.0 reported two passed and one failed in 0.14 seconds. The health test failed with assert 500 == 200 at line 18. The home and invalid endpoint tests passed.

### 2. Submit the regression for remote CI validation

```bash
git -C ~/DSO-TAP add CI-CD/Software-Factory/app.py
git -C ~/DSO-TAP commit -m "Introduce intentional health endpoint regression for CI validation"
git -C ~/DSO-TAP push -u origin ci/quality-gate-demo
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr create --repo winniechia/DSO-TAP --base main --head ci/quality-gate-demo --title "CI Lab: Demonstrate automated quality gate" --body "Controlled CI competency demonstration. Intentionally introduces an HTTP 500 health endpoint regression to verify automated failure detection. Do not merge until the regression is fixed and all required checks pass."
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr checks 1 --repo winniechia/DSO-TAP --watch
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run view 46548433237 --repo winniechia/DSO-TAP --log-failed
```

Commit 8824482 created PR #1. Remote run 46548433237 failed build-test-scan in 13 seconds (job 142305208210); publish was skipped (job 142305330817). Remote Python 3.14.10 and pytest 9.2.0 reproduced the same assertion failure, with two passed and one failed in 0.14 seconds and exit code 1. Container build and scan were not reached.

### 3. Enforce the required quality gate

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api repos/winniechia/DSO-TAP/branches/main/protection
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api 'repos/winniechia/DSO-TAP/rulesets?includes_parents=true'
```

Classic branch protection returned HTTP 404 (Branch not protected). The ruleset query returned an empty array. With explicit approval, a temporary repository ruleset was created:

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api --method POST repos/winniechia/DSO-TAP/rulesets --input - <<'JSON'
{
  "name": "DSO-TAP CI Quality Gate",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": [],
  "conditions": {"ref_name": {"include": ["refs/heads/main"], "exclude": []}},
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "pull_request", "parameters": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews_on_push": false,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": false
    }},
    {"type": "required_status_checks", "parameters": {
      "strict_required_status_checks_policy": false,
      "required_status_checks": [{"context": "build-test-scan"}]
    }}
  ]
}
JSON
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr view 1 --repo winniechia/DSO-TAP --json number,state,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup
```

The API returned active ruleset ID 28439999 with no bypass actors and current_user_can_bypass set to never. PR #1 reported OPEN, MERGEABLE, and BLOCKED, with build-test-scan FAILURE and publish SKIPPED. MERGEABLE describes conflict status; BLOCKED describes policy eligibility. No attempt was made to merge the broken code. The ruleset ID is historical evidence only; the ruleset was removed during cleanup.

### 4. Correct the regression

```bash
sed -i 's/return jsonify(status="healthy"), 500/return jsonify(status="healthy"), 200/' ~/DSO-TAP/CI-CD/Software-Factory/app.py
git -C ~/DSO-TAP diff -- CI-CD/Software-Factory/app.py
~/DSO-TAP/CI-CD/Software-Factory/.venv/bin/python -m pytest ~/DSO-TAP/CI-CD/Software-Factory/test_app.py -v
git -C ~/DSO-TAP add CI-CD/Software-Factory/app.py
git -C ~/DSO-TAP commit -m "Fix health endpoint regression and restore HTTP 200"
git -C ~/DSO-TAP push origin ci/quality-gate-demo
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr checks 1 --repo winniechia/DSO-TAP --watch
```

Commit e780a2a restored the original behavior. All three original tests passed in 0.07 seconds. However, GitHub reported no checks on the feature branch after the push.

### 5. Troubleshoot the path filter and improve coverage

```bash
git -C ~/DSO-TAP diff --name-only origin/main...HEAD
```

The empty output confirmed no net changed files relative to the locally tracked main branch. This supported the path-filter diagnosis: restoring the application exactly to its original state left no matching PR file difference. A new commit alone is not sufficient to trigger a path-filtered workflow.

Rather than weaken the ruleset or create a meaningless change, add a useful test of the health endpoint's unsupported POST method:

```bash
cat >> ~/DSO-TAP/CI-CD/Software-Factory/test_app.py <<'PY'


def test_health_rejects_post():
    with app.test_client() as client:
        response = client.post("/health")
        assert response.status_code == 405
PY
~/DSO-TAP/CI-CD/Software-Factory/.venv/bin/python -m pytest ~/DSO-TAP/CI-CD/Software-Factory/test_app.py -v
git -C ~/DSO-TAP add CI-CD/Software-Factory/test_app.py
git -C ~/DSO-TAP commit -m "Add automated test for unsupported health endpoint method"
git -C ~/DSO-TAP push origin ci/quality-gate-demo
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr checks 1 --repo winniechia/DSO-TAP --watch
```

All four local tests passed in 0.07 seconds. Commit 7fda604 added six lines. Remote run 46550373731 reported build-test-scan SUCCESS in 52 seconds (job 142311852772), publish SKIPPED (job 142312277988), and no failing or pending checks. The original tests and application behavior were preserved.

| Test | Expected HTTP status | Local result |
|---|---:|---|
| test_home | 200 | PASS |
| test_health | 200 | PASS |
| test_invalid_endpoint | 404 | PASS |
| test_health_rejects_post | 405 | PASS |

### 6. Verify eligibility and merge without bypass

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr view 1 --repo winniechia/DSO-TAP --json number,state,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr merge 1 --repo winniechia/DSO-TAP --merge
```

The PR reported CLEAN, MERGEABLE, OPEN, build-test-scan SUCCESS, and publish SKIPPED. The normal merge succeeded while the ruleset remained active. No admin bypass was used. A merge commit preserved the three experimental commits.

### 7. Verify main pipeline and publication

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run list --repo winniechia/DSO-TAP --workflow software-factory.yml --branch main --limit 3
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run watch 46555808950 --repo winniechia/DSO-TAP --exit-status
```

Main push run 46555808950 completed successfully. Build-test-scan took 33 seconds (job 142330444378): dependency installation, automated tests, build, image export, security quality gate and artifact upload all succeeded. Publish took 12 seconds (job 142330706831): artifact download, image load, GHCR authentication, image publication and logout all succeeded. The successful job is publication evidence; no independent digest or runtime verification was performed for this image.

### 8. Restore the repository baseline

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api --method DELETE repos/winniechia/DSO-TAP/rulesets/28439999
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh api 'repos/winniechia/DSO-TAP/rulesets?includes_parents=true'
git -C ~/DSO-TAP switch main
git -C ~/DSO-TAP pull --ff-only origin main
git -C ~/DSO-TAP branch -d ci/quality-gate-demo
git -C ~/DSO-TAP push origin --delete ci/quality-gate-demo
git -C ~/DSO-TAP status
```

The ruleset query returned []. The local main fast-forwarded from 294d238 to 2f3a8cc, integrating six added lines in test_app.py. Both feature branches were deleted. Final status: on main, up to date with origin/main, nothing to commit, working tree clean. The merged history and new test remain.

## Troubleshooting and Lessons Learned

| Problem | Evidence and resolution | Lesson |
|---|---|---|
| Application regression | Local and remote assertion 500 == 200; restored HTTP 200 | Tests detect behavior regressions before integration |
| Missing checks after correction | Empty three-dot diff; added HTTP 405 test; subsequent PR check succeeded | Path filters depend on changed files, not merely new commits |
| Detection versus enforcement | Initial repository had no ruleset; active required check produced BLOCKED, then CLEAN | CI detects failures; branch policy enforces eligibility |
| PR versus main publishing | Both PR runs skipped publish; main push published successfully | Validate proposed changes without granting PR publication |

## Hands-on Completion Checkpoint

| # | Verification | Result |
|---:|---|---|
| 1 | Initial repository status | PASS |
| 2 | Feature branch created | PASS |
| 3 | Controlled regression introduced | PASS |
| 4 | Local failure detected | PASS |
| 5 | PR #1 created | PASS |
| 6 | Remote failure detected | PASS |
| 7 | Assertion root cause confirmed | PASS |
| 8 | Publish skipped | PASS |
| 9 | Temporary ruleset created | PASS |
| 10 | BLOCKED state verified | PASS |
| 11 | HTTP 200 restored | PASS |
| 12 | Original three tests passed | PASS |
| 13 | Missing CI checks investigated | PASS |
| 14 | HTTP 405 test added | PASS |
| 15 | Four local tests passed | PASS |
| 16 | Remote CI recovered | PASS |
| 17 | CLEAN state verified | PASS |
| 18 | Protected merge succeeded | PASS |
| 19 | Main workflow triggered | PASS |
| 20 | GHCR publish job succeeded | PASS |
| 21 | Temporary ruleset removed and verified | PASS |
| 22 | Local main synchronized | PASS |
| 23 | Local feature branch deleted | PASS |
| 24 | Remote feature branch deleted | PASS |
| 25 | Working tree clean | PASS |

**Hands-on result: 25/25 PASS.**

## How to Explain It to an Evaluator

I implemented and validated a Continuous Integration workflow using GitHub Actions, pytest, Docker, Trivy, and GitHub branch rulesets. I intentionally introduced an application regression and demonstrated automated failure detection locally and remotely. A required status check made the PR ineligible for merging. After correcting the regression, I diagnosed a path-filter issue and expanded automated test coverage. I then merged the validated changes without bypassing branch protection. The main pipeline successfully built, scanned, and published the verified container image to GHCR.

### 30-Second Demo

Open PR #1, show the failed run and its health assertion, then show the recovered run and merged PR. Explain the historical BLOCKED and CLEAN API results. Open the main push run and show both successful jobs. Finish by showing the four automated tests and explaining why PR publishing was skipped.

## Limitations and Design Decisions

- The temporary ruleset was removed as approved; main is not permanently protected by this lab. The deleted ruleset is not a live evidence link.
- This solo-developer exercise required zero approving reviews and did not require strict branch freshness. No bypass actors were configured.
- The blocked state was observed; an actual failed merge attempt was not performed.
- The additional HTTP 405 test was a deliberate troubleshooting and coverage improvement outside the initial plan.
- A merge commit was chosen to preserve the regression and recovery history.
- A repository-wide required check combined with path filters can block unrelated PRs. A production design should account for this before permanent enforcement.
- PR publishing was skipped according to workflow results; registry absence was not independently checked.
- Successful publication was verified from job output, not an independent digest or runtime test. The recovered remote job passed, but its individual test log was not separately inspected.
- Artifact retention is one day; historical logs and artifacts may expire.
- No AWS, Kubernetes, or LFM resources were modified during this lab. No deployment or billing audit was performed.
- The existing workflow was reused without configuration changes. Continuous Delivery, Continuous Deployment, and GitOps are separate competencies.

