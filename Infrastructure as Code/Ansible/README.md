# Ansible

## Demonstration Requirements

1) demonstarte ability to run an ansible playbook to configure server

2) demonstarte ability to write an ansible role to reduce repetition in code

Original wording retained. Both hands-on requirements passed on December 8, 2026.

## Quick Navigation & Live Evidence

| Requirement | Independent documentation | Assessment |
|---|---|---|
| 1 | [Run an Ansible playbook](01-run-ansible-playbook.md) | PASS |
| 2 | [Write a reusable Ansible role](02-write-ansible-role.md) | PASS |

[Configuration](ansible.cfg) | [Inventory](inventory.ini) | [Standalone](standalone.yml) | [Development](development.yml) | [Production](production.yml) | [Tasks](roles/webserver/tasks/main.yml) | [Defaults](roles/webserver/defaults/main.yml) | [Handler](roles/webserver/handlers/main.yml) | [Template](roles/webserver/templates/index.html.j2)

[PR #10](https://github.com/winniechia/DSO-TAP/pull/10) | [Implementation](https://github.com/winniechia/DSO-TAP/commit/82bf7a9) | [Merge](https://github.com/winniechia/DSO-TAP/commit/116dc5e)

CI workflow, registry and automated test reports: N/A for this local lab.

## Rebuild instructions

From the repository root, enter `Infrastructure as Code/Automation-Tools`. If the environment is absent, run:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-galaxy collection install -r requirements.yml -p ./collections
cd ../Ansible
```

From the Ansible directory, with Docker running and names/ports available:

```bash
docker run -d --name dso-tap-ansible-dev -p 127.0.0.1:8093:80 ubuntu:24.04 sleep infinity
docker run -d --name dso-tap-ansible-prod -p 127.0.0.1:8094:80 ubuntu:24.04 sleep infinity
../Automation-Tools/.venv/bin/ansible webservers -m ansible.builtin.raw -a 'command -v python3 || (apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y python3)'
../Automation-Tools/.venv/bin/ansible webservers -m ansible.builtin.ping
```

Run the requirement-specific commands below in order (standalone first, then roles). After both demonstrations, remove only the two lab containers:

```bash
docker rm -f dso-tap-ansible-dev dso-tap-ansible-prod
docker ps -a
```

The consolidated rebuild procedure was not independently rerun. Ubuntu tags and apt packages are not immutable.

## Third-Grade Analogy

A teacher gives an assistant a classroom checklist. When multiple classrooms need the same preparation, the teacher creates one reusable package and supplies each classroom's name separately.

| Term | Analogy |
|---|---|
| Inventory | Classroom list |
| Playbook | Work order |
| Role | Reusable instruction package |
| Tasks | Instructions |
| Defaults | Standard settings |
| Variables | Classroom-specific settings |
| Template | Reusable sign |
| Handler | Action triggered by a change |
| Idempotency | No unnecessary rearrangement |

## Environment and Architecture

WSL2 controller, Ansible Core 2.22.1, Python 3.14.4, existing Automation-Tools virtual environment and Docker collection. Two Ubuntu 24.04 containers simulate development and production on localhost ports 8093 and 8094.

```text
standalone.yml -> development
development.yml -> webserver role -> development
production.yml  -> webserver role -> production
```

## Steps Taken

Verified controller, created branch and inventory, recorded Docker baseline, created nodes, bootstrapped Python and verified ping. Wrote and executed standalone playbook, verified HTTP 200. Created role defaults, five tasks, template and reload handler. Validated and executed both role playbooks, checked headers and customized content, repeated execution and verified zero changes. Removed lab containers, committed nine files (117 insertions), merged PR #10 and verified clean main at 116dc5e before documentation.

## Actual Evidence

| Run | Node | ok | changed | failed | unreachable |
|---|---|---:|---:|---:|---:|
| Standalone | Development | 4 | 3 | 0 | 0 |
| Role first | Development | 7 | 3 | 0 | 0 |
| Role first | Production | 7 | 5 | 0 | 0 |
| Role repeat | Development | 6 | 0 | 0 | 0 |
| Role repeat | Production | 6 | 0 | 0 | 0 |

Both role pages returned HTTP 200 with correct environment and hostname, and Server: nginx without a version. Reload ran on first execution only. Nine original containers remained, two running and seven stopped.

## Lessons Learned

Inventory controls targeting; syntax validation must be followed by functional checks. Roles centralize tasks and templates, play variables override defaults, and handlers respond to changed configuration. Five shared tasks replace ten hypothetical duplicated definitions across two playbooks; this is not a measured total code reduction.

## How to Explain It to an Evaluator

Requirement 1: I configured Nginx using a standalone Ansible playbook and verified the correct page with HTTP 200.

Requirement 2: I wrote one reusable role containing five tasks, defaults, a Jinja2 template and a conditional reload handler. Two playbooks reused it with different variables. Both returned HTTP 200 and repeated execution produced zero changes without a reload.

## Problems and Limitations

The DSA deprecation warning did not block execution. Partial bootstrap logs were supplemented by successful ping on both nodes. Shared local dependencies are required; no real production deployment, dedicated CI, full security assessment, pre-change header comparison, invalid configuration rollback or independent fresh rebuild was verified. Existing applications were not independently retested after cleanup. Default title/environment fallback was not separately executed. Formal competency category was not independently verified.

## Acceptance Assessment

Both hands-on requirements: PASS (2/2). Resource cleanup and implementation merge verified. See independent documents for exact commands and evidence.
