# Auto Unit Testing

[![Auto Builds and Unit Tests](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml/badge.svg?branch=main&event=push)](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml)

**Hands-on result: PASS — 2/2 competency requirements demonstrated on December 1, 2026 (Pacific time).**

## Quick Navigation & Live Evidence

| Resource | Link |
|---|---|
| Requirement 1 | [Automated unit tests](01-automated-unit-tests.md) |
| Requirement 2 | [Pipeline integration](02-pipeline-integration.md) |
| Existing pipeline | [Auto Builds](../Auto-Builds/README.md) |
| Demonstration source | [order.py](order.py) |
| Automated tests | [test_order.py](test_order.py) |
| Test dependencies | [requirements-test.txt](requirements-test.txt) |
| Generated-file exclusions | [.gitignore](.gitignore) |
| Pipeline configuration | [auto-builds.yml](../../.github/workflows/auto-builds.yml) |
| Live dashboard | [Auto Builds workflow](https://github.com/winniechia/DSO-TAP/actions/workflows/auto-builds.yml) |
| Initial success | [Run 46800357663](https://github.com/winniechia/DSO-TAP/actions/runs/46800357663) |
| Expected failure | [Run 46800999468](https://github.com/winniechia/DSO-TAP/actions/runs/46800999468) |
| Recovery | [Run 46801182540](https://github.com/winniechia/DSO-TAP/actions/runs/46801182540) |
| PR validation | [Run 46801369087](https://github.com/winniechia/DSO-TAP/actions/runs/46801369087) |
| Main validation | [Run 46801555479](https://github.com/winniechia/DSO-TAP/actions/runs/46801555479) |
| Integration | [PR #5](https://github.com/winniechia/DSO-TAP/pull/5) |
| Registry | N/A — this workflow uploads build artifacts rather than publishing registry images |

The badge represents the shared Auto Builds workflow, not an independent unit-testing workflow. Historical artifacts expire after one day.

## Third-Grade Analogy: The Toy Factory

Imagine a factory making toy cars. Before assembling a car, inspectors check its wheels, doors, batteries and motors individually. They compare each result with the expected answer. They can use a pretend battery to test a component without connecting a real power supply. If any inspection fails, the factory stops assembly but saves the inspection report. After correcting the problem, the inspectors repeat their checks before assembly resumes.

| Toy factory | Technical term |
|---|---|
| Individual component | Function |
| Component inspection | Unit test |
| Expected answer | Assertion |
| Inspector | pytest |
| Reusable inspection materials | Fixture |
| Pretend external device | Mock |
| Repeated checks with different inputs | Parameterization |
| Portion of executable code exercised | Statement coverage |
| Different decision paths exercised | Branch coverage |
| Minimum inspection requirement | Coverage threshold |
| Inspection report | JUnit XML |
| Coverage report | Coverage XML |
| Inspection checkpoint | Quality gate |
| Assembly line | CI/CD pipeline |
| Finished product | Build artifact |
| Correction and reinspection | Recovery |

## Competency Requirements

### Separate demonstration documents

1. [Demonstrate ability to set up and run a series of automated unit tests](01-automated-unit-tests.md) — PASS
2. [Demonstrate ability to add automated tests into an existing pipeline](02-pipeline-integration.md) — PASS


| Requirement | Evidence | Result |
|---|---|---|
| Demonstrate ability to set up and run a series of automated unit tests | 23 local and hosted tests passed | PASS |
| Demonstrate ability to add automated tests into an existing pipeline | Existing Auto Builds workflow extended; success, failure, recovery, PR and main execution verified | PASS |

## Architecture and Scope

The lab extends the existing Auto Builds workflow rather than creating another workflow. An isolated educational Python order-processing module demonstrates function-level testing. The original Software Factory Flask application, its four existing endpoint tests, and its separate workflow remain unchanged. The order module is not part of the Docker application being built; this is a demonstration of pipeline integration, not proof of coverage of that application.

```text
Push / pull request / manual dispatch
  -> Checkout and validate build script
  -> Set up Python and install test dependencies
  -> Run pytest with branch coverage and 90% minimum
  -> Upload test reports (even when tests fail)
     PASS -> Docker build -> checksum verification -> build artifact
     FAIL -> downstream build and artifact steps skipped
```

## Environment and Tools

- Ubuntu WSL2 on Windows, Docker Desktop, Git and GitHub CLI.
- Local Python 3.14.4; hosted Python 3.14.10 observed in initial run.
- pytest 9.2.0 and pytest-cov 7.0.0; hosted coverage 7.18.0.
- GitHub-hosted Actions runner, existing Auto Builds workflow.
- No AWS resources provisioned or Kubernetes changes required.

## Steps Taken and Commands

## 1) Demonstrate ability to set up and run a series of automated unit tests

### 1. Inspect existing implementation

Checked repository status and reviewed Software Factory app.py and test_app.py. Existing tests exercise Flask endpoints (home, health, invalid route and unsupported method). Created branch auto-builds/unit-testing and a separate Auto-Unit-Testing directory to demonstrate isolated function tests without changing the application.

```bash
git -C ~/DSO-TAP status --short --branch
git -C ~/DSO-TAP switch -c auto-builds/unit-testing
mkdir -p ~/DSO-TAP/CI-CD/Auto-Unit-Testing
```

### 2. Implement source and tests

Created order.py with calculate_total, apply_discount, validate_order and process_order. Created test_order.py using parameterization, fixtures, assertions, pytest.raises and unittest.mock.Mock. Payment success, invalid orders and simulated payment failures are tested without external transactions.

| Category | Cases |
|---|---:|
| Calculate total: normal and boundary values | 4 |
| Invalid price or quantity | 2 |
| Discount: normal and boundary values | 4 |
| Invalid discount or total | 3 |
| Order validation | 7 |
| Payment processing | 3 |
| Total | 23 |

### 3. Run tests locally

```bash
cd ~/DSO-TAP/CI-CD/Auto-Unit-Testing
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-test.txt
.venv/bin/python -m pytest -v
.venv/bin/python -m pytest --cov=order --cov-branch --cov-report=term-missing --junitxml=/tmp/dso-tap-unit-tests.xml
```

The virtual environment isolates dependencies. pytest discovers and runs the tests; pytest-cov measures statement and branch coverage. JUnit XML records machine-readable test results. Local execution returned 23 passed, 14 statements with zero missed, six branches with zero partial branches, and 100% coverage.

## 2) Demonstrate ability to add automated tests into an existing pipeline

### 4. Integrate into the existing pipeline

Added Auto-Unit-Testing path filters for push and pull_request events. Inserted Python setup, dependency installation, testing and report upload before the existing Docker build. The test command is:

```bash
python -m pytest -v --cov=order --cov-branch --cov-report=term-missing --cov-report=xml:coverage.xml --cov-fail-under=90 --junitxml=test-results.xml
```

The coverage threshold causes pytest to return a failure when measured coverage is insufficient. The report upload uses if: always() so reports can be preserved after a test failure; missing reports generate a warning. The existing build, checksum verification and artifact upload retain their default success conditions. Reports and build artifacts have one-day retention.

### 5. Exclude generated files and publish implementation

Git status revealed .coverage and __pycache__ files. Added a directory-scoped .gitignore for virtual environments, caches and generated reports. Staged only the five intended files and committed the implementation.

```bash
git -C ~/DSO-TAP add .github/workflows/auto-builds.yml CI-CD/Auto-Unit-Testing/{.gitignore,order.py,test_order.py,requirements-test.txt}
git -C ~/DSO-TAP commit -m "Add automated unit tests and integrate testing into existing build pipeline"
git -C ~/DSO-TAP push -u origin auto-builds/unit-testing
```

Commit [274733d](https://github.com/winniechia/DSO-TAP/commit/274733d) triggered run 46800357663. Hosted logs confirmed 23 passed in 0.20 seconds, 100% coverage and the 90% threshold reached. Test report artifact ID 15564724482 (1113 bytes) and build artifact ID 15565987017 (20226261 bytes) were successfully uploaded.

### 6. Demonstrate the failure quality gate

On the feature branch only, changed one expected result from 30 to 999. Committed and pushed the deliberate assertion error as [84786c3](https://github.com/winniechia/DSO-TAP/commit/84786c3).

```bash
sed -i 's/(10, 3, 30)/(10, 3, 999)/' ~/DSO-TAP/CI-CD/Auto-Unit-Testing/test_order.py
git -C ~/DSO-TAP commit -am "Demonstrate unit test failure quality gate"
git -C ~/DSO-TAP push
```

Run 46800999468 failed as expected. The job step conclusions were inspected:

| Step | Observed conclusion |
|---|---|
| Run automated unit tests | failure |
| Upload unit test reports | success |
| Build application | skipped |
| Verify artifact integrity | skipped |
| Upload build artifacts | skipped |

The exact failed-test count was not separately inspected in the failure logs. The verified evidence is the failed test step and skipped downstream build steps.

### 7. Restore and verify recovery

```bash
git -C ~/DSO-TAP revert --no-edit 84786c3
git -C ~/DSO-TAP push
```

Recovery commit [b7cf249](https://github.com/winniechia/DSO-TAP/commit/b7cf249) restored the correct assertion. Run 46801182540 succeeded. Git revert preserved the original failure and recovery history.

### 8. Validate and merge the pull request

Created PR #5. Both push and pull-request checks passed before merging. Used a merge commit to preserve history and deleted the remote feature branch. Main run 46801555479 completed successfully.

GitHub CLI commands used the isolated DSO-TAP authentication configuration to avoid affecting unrelated account settings:

```bash
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr checks 5 --repo winniechia/DSO-TAP --watch
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh pr merge 5 --repo winniechia/DSO-TAP --merge --delete-branch
GH_CONFIG_DIR="$HOME/.config/gh-dso-tap" gh run watch 46801555479 --repo winniechia/DSO-TAP --exit-status
```

### 9. Synchronize and clean up

```bash
git -C ~/DSO-TAP switch main
git -C ~/DSO-TAP pull --ff-only origin main
git -C ~/DSO-TAP branch -d auto-builds/unit-testing
git -C ~/DSO-TAP status --short --branch
git -C ~/DSO-TAP diff --stat 7bfde06 HEAD
```

Local main synchronized to [7f0d38e](https://github.com/winniechia/DSO-TAP/commit/7f0d38e). Both feature branches were deleted. Final status was clean and the baseline comparison showed exactly five files changed and 156 insertions. The original Software Factory source and workflow were not modified. Local virtual environment and ignored test outputs were retained.

## Verified Results

| Metric | Observed result |
|---|---|
| Local tests | 23/23 passed |
| Initial hosted tests | 23/23 passed |
| Statements / missed | 14 / 0 |
| Branches / partial | 6 / 0 |
| Statement and branch coverage | 100% |
| Coverage threshold | 90%, reached |
| Hosted test duration | 0.20 seconds |
| Initial hosted run | Success, 30 seconds |
| Intentional failure | Expected failure, 13 seconds |
| Recovery run | Success, 30 seconds |
| PR checks | Two successful checks, zero failing or pending |
| Main run | Success |
| Hands-on runs | Five: four successful, one expected failure |

The five-run count describes the hands-on exercise before documentation publication. Detailed coverage and artifact evidence came from the initial hosted run; recovery, PR and main conclusions were verified without inspecting every log.

## Problems Encountered and Lessons Learned

| Problem or scenario | Resolution and lesson |
|---|---|
| Generated coverage and cache files appeared as untracked | Scoped ignore rules prevent accidental commits; source and generated evidence have different lifecycles. |
| Deliberately incorrect assertion | The test step failed and blocked downstream builds; testing must be a gate, not merely an informational step. |
| Need diagnostic evidence after failure | Always-run report upload preserves available reports for troubleshooting. |
| Need to restore correct behavior | Git revert preserves auditable history instead of rewriting it. |
| Need to extend automation | Reuse the existing workflow and preserve its build and checksum steps. |

## Key Technical Concepts

Unit tests isolate individual functions. Parameterization repeats test logic with different data. Fixtures supply reusable inputs and dependencies. Mocks simulate external services and allow interaction assertions. Statement and branch coverage measure exercised code, not correctness. A quality gate uses test exit status to prevent downstream work. JUnit and coverage XML provide machine-readable evidence. Fail-fast ordering avoids unnecessary builds after failed validation.

## How to Explain It to an Evaluator

I developed an isolated Python order-processing module and implemented 23 automated unit tests with pytest. The tests covered normal operations, boundary conditions, invalid inputs, exceptions and simulated payment interactions. I achieved 100% statement and branch coverage for the demonstration module and integrated the tests into my existing GitHub Actions Auto Builds pipeline with a 90% coverage threshold. I intentionally introduced a failing assertion and verified that the pipeline skipped Docker build and build artifact publication while successfully uploading test reports. After restoring the assertion, I verified recovery, pull request checks and main branch execution.

## 30-Second Demo Summary

I added 23 automated unit tests to an existing build pipeline using pytest and pytest-cov. The demonstration module achieved 100% statement and branch coverage. Tests run before Docker build with a 90% minimum coverage threshold. I deliberately failed a test and verified that reports were uploaded but the build was skipped. I reverted the failure, confirmed recovery and merged the verified changes into main.

## Limitations and Design Decisions

- The educational order module is separate from the containerized Flask application; coverage does not represent the entire Software Factory.
- Full measured coverage does not guarantee defect-free code. Floating-point rounding and loose input type validation are limitations of the demonstration module.
- The 90% threshold was reached, but a separate below-threshold failure was not exercised.
- The deliberate assertion failure verified the test gate, not an enforced repository merge restriction. No branch protection rule was added.
- Payment interactions were mocked; no real payment service was contacted.
- Report upload succeeded, but report archives were not downloaded and independently parsed.
- Reports expire after one day; historical run links may remain available longer.
- Direct test dependencies are pinned, but transitive dependencies and Python patch versions are not fully locked.
- Existing Auto Builds workflow was extended; no separate unit-test workflow was created.
- The CI-CD directory is a technical classification, not a verified mapping to the formal competency workbook.
- No AWS resources were provisioned; no independent billing audit or unrelated service health check was performed.

## Hands-on Completion Checkpoint

- [x] Set up and run automated unit tests.
- [x] Measure statement and branch coverage.
- [x] Integrate tests into an existing pipeline.
- [x] Verify successful hosted tests and report upload.
- [x] Verify expected failure and skipped downstream build.
- [x] Restore tests and verify recovery.
- [x] Validate PR and main execution.
- [x] Clean feature branches and verify intended changes.

**Hands-on competency result: PASS (2/2).** Documentation publication and post-publication verification are tracked separately.
