# 1) Demonstrate ability to set up and run a series of automated unit tests

**Result: PASS**

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Source](order.py) | [Tests](test_order.py) | [Dependencies](requirements-test.txt) | [Ignore rules](.gitignore)

Local terminal evidence is recorded below. Independent workflow badge and registry: N/A for this local demonstration.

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

## Steps Taken and Commands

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

## Verified Results

23/23 local tests passed; 14 statements, zero missed; six branches, zero partial; 100% statement and branch coverage. JUnit report generated at /tmp/dso-tap-unit-tests.xml. Local Python 3.14.4, pytest 9.2.0 and pytest-cov 7.0.0.

## Problems and Lessons Learned

Generated coverage and cache files appeared in Git status; scoped ignore rules were added during integration. Parameterization, fixtures and mocks make tests repeatable without real payment transactions. Coverage measures execution, not correctness.

## How to Explain It to an Evaluator

I created an isolated Python order-processing module and ran 23 automated tests covering normal inputs, boundaries, invalid inputs, exceptions and mocked payment interactions. All tests passed with 100% measured statement and branch coverage.

## 30-Second Demo Summary

Show order.py and test_order.py, then run pytest with branch coverage using the commands above. Explain the 23 passing cases and mocked payment dependency.

## Limitations

The educational module is not the containerized Flask application. Full coverage does not guarantee correctness; floating-point rounding and loose input validation remain limitations. No real payment service was contacted.

## Completion Checkpoint

- [x] Create testable functions and automated tests.
- [x] Run tests locally and measure coverage.
- [x] Generate JUnit evidence.

**Requirement 1: PASS.**
