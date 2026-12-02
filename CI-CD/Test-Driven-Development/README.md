# Test Driven Development (TDD)

**Demonstration requirement:** demo experience with test driven development

## Quick Navigation & Live Evidence

- [Implementation](shipping.py)
- [Automated tests](test_shipping.py)
- [Test dependencies](requirements-test.txt)
- [Local artifact exclusions](.gitignore)
- [Commit history](https://github.com/winniechia/DSO-TAP/commits/main/CI-CD/Test-Driven-Development)
- [Pull Request #7](https://github.com/winniechia/DSO-TAP/pull/7)
- [Merge commit](https://github.com/winniechia/DSO-TAP/commit/0a747de)
- Dedicated workflow dashboard, run records, dynamic CI badge, container registry and deployment dashboard: N/A (local test demonstration).

## Third-Grade Analogy

Imagine building a shipping calculator for a school store. The teacher prepares answer cards first. The student checks that the unfinished calculator cannot give the required answer (RED), builds just enough to produce the right answer (GREEN), then improves its design without changing the answers (REFACTOR).

| School store analogy | Technical term |
|---|---|
| Answer card | Unit test |
| Missing or incorrect answer | RED |
| Correct answer | GREEN |
| Improve the calculator design | REFACTOR |
| Recheck old answers | Regression testing |
| Check amounts around the free shipping limit | Boundary testing |
| Check each decision path | Branch coverage |
| Record each improvement | Git commit |
| Combine completed work | Pull request |

## Environment and Requirements

Ubuntu WSL2; Python 3.14.4; pytest 9.2.0; pytest-cov 7.0.0. Work directory: `~/DSO-TAP/CI-CD/Test-Driven-Development`. Feature branch: `tdd/shipping-calculator`.

The educational calculator charges $5 below $50, charges $0 at or above $50, and rejects negative amounts with ValueError.

## Steps Taken

1. Created a feature branch and dedicated directory.
2. Created an isolated virtual environment with `python3 -m venv .venv`, installed pinned test dependencies and excluded generated artifacts with .gitignore.
3. Wrote the standard shipping test before creating shipping.py. Ran pytest and observed a missing-module collection error. Committed the test, implemented the minimum $5 return, reran tests and committed GREEN.
4. Added a $50 free-shipping test, observed the expected assertion failure, committed RED, implemented the threshold, verified both tests and committed GREEN.
5. Added a negative amount test using pytest.raises(ValueError), observed the expected missing exception, committed RED, implemented validation, verified three tests and committed GREEN.
6. Extracted named shipping constants and added a docstring. Verified all three tests and 100% coverage before committing REFACTOR.
7. Added parameterized boundary regression tests for $0, $49.99, $50 and $100. Verified seven tests and 100% coverage before committing the tests.
8. Pushed the branch, created PR #7 and merged using a merge commit to preserve all eight development commits. The CLI reported deletion of both feature branches. Verified main was synchronized with origin/main and the working tree was clean; four files and 49 insertions were recorded before documentation.

## Chronological Commit Evidence

| Commit | Stage | Observed local evidence |
|---|---|---|
| [11ae5e7](https://github.com/winniechia/DSO-TAP/commit/11ae5e7) | RED 1 | Missing shipping module; collection error, zero tests collected |
| [9385c23](https://github.com/winniechia/DSO-TAP/commit/9385c23) | GREEN 1 | 1 passed |
| [8f31eeb](https://github.com/winniechia/DSO-TAP/commit/8f31eeb) | RED 2 | 1 failed, 1 passed; assert 5 == 0 |
| [4dab304](https://github.com/winniechia/DSO-TAP/commit/4dab304) | GREEN 2 | 2 passed |
| [f609b30](https://github.com/winniechia/DSO-TAP/commit/f609b30) | RED 3 | 1 failed, 2 passed; DID NOT RAISE ValueError |
| [77c6e73](https://github.com/winniechia/DSO-TAP/commit/77c6e73) | GREEN 3 | 3 passed |
| [262c7f3](https://github.com/winniechia/DSO-TAP/commit/262c7f3) | REFACTOR | 3 passed; 100% coverage |
| [fa21a74](https://github.com/winniechia/DSO-TAP/commit/fa21a74) | Boundary regression tests | 7 passed; 100% coverage |

The first RED was a collection error, not an executed assertion failure. The next two RED stages were executed test failures. The actual code refactor occurred after the third GREEN; the final boundary tests were regression tests, not additional RED cycles.

## Reproduce the Final Tests

From the repository root:

```bash
cd CI-CD/Test-Driven-Development
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-test.txt
.venv/bin/python -m pytest -v --cov=shipping --cov-branch --cov-report=term-missing --cov-fail-under=100
```

The virtual environment isolates dependencies; pytest runs automated tests; --cov selects the implementation, --cov-branch measures decision paths, --cov-report=term-missing reports uncovered lines, and --cov-fail-under=100 enforces the coverage threshold.

## Final Test Evidence

| Input | Expected | Actual result |
|---|---|---|
| $20 | $5 | PASS |
| $50 | $0 | PASS |
| -$1 | ValueError | PASS |
| $0 | $5 | PASS |
| $49.99 | $5 | PASS |
| $50 (parameterized) | $0 | PASS |
| $100 | $0 | PASS |

Observed local output:

```text
Name          Stmts   Miss Branch BrPart  Cover   Missing
---------------------------------------------------------
shipping.py       8      0      4      0   100%
---------------------------------------------------------
TOTAL             8      0      4      0   100%
Required test coverage of 100% reached. Total coverage: 100.00%
7 passed in 0.03s
```

## Problems Encountered and Root Causes

| Observed RED | Root cause | Resolution |
|---|---|---|
| ModuleNotFoundError | Implementation module did not exist | Created shipping.py |
| AssertionError: assert 5 == 0 | Free shipping logic missing | Implemented threshold |
| DID NOT RAISE ValueError | Negative amount validation missing | Added exception handling |

These were intentional test-first failures, not unexpected infrastructure faults. A stale local remote-tracking reference remained after branch deletion; it did not affect the merged history.

## Lessons Learned

- Write tests before corresponding implementation and verify the expected failure reason.
- Implement only enough functionality to meet the current requirement.
- Refactor while keeping existing tests green.
- Use parameterized regression tests to cover critical boundary values.
- Coverage measures execution, not universal correctness.
- Preserve individual commits to demonstrate the sequence of test-first development.

## How to Explain It to an Evaluator

I demonstrated Test Driven Development by building a Python shipping calculator using three RED-GREEN cycles followed by verified refactoring and boundary regression testing. All seven final tests passed with 100% statement and branch coverage. Eight independent commits preserve the test-first development history, merged through GitHub PR #7.

## Scope and Limitations

This is an isolated educational Python module, not a production billing system. Currency precision, arbitrary input types and all possible values were not validated. No existing CI/CD pipeline was modified or remote CI execution verified for this lab. No AWS resources, Docker containers or Kubernetes deployments were needed. No cloud billing audit was performed.

## Final Technical Checkpoint

| Requirement | Result |
|---|---|
| Test-first RED evidence | PASS: three stages |
| GREEN implementation evidence | PASS: three stages |
| Behavior-preserving refactoring | PASS |
| Final automated tests | PASS: 7/7 |
| Statement and branch coverage | PASS: 100% |
| Independent development commits | PASS: 8/8 |
| PR merge and synchronized main | PASS |
| Working tree clean before documentation | PASS |

**Demonstration requirement: PASS.**
