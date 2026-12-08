# 1) demonstarte ability to run an ansible playbook to configure server

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Standalone playbook](standalone.yml) | [Inventory](inventory.ini) | [Configuration](ansible.cfg) | [Role demonstration](02-write-ansible-role.md)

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

A school assistant follows a checklist to prepare a classroom and then checks that the equipment works.

| Term | Analogy |
|---|---|
| Ansible | School assistant |
| Inventory | Classroom list |
| Playbook | Instruction manual |
| Task | Individual instruction |
| Module | Specialized tool |
| Desired state | Prepared classroom |
| HTTP verification | Checking equipment |

## Steps Taken

1. Verified Ansible Core 2.22.1, controller Python 3.14.4, Jinja2 3.1.6 and PyYAML 6.0.4.
2. Created a dedicated branch and project configuration referencing the existing collections.
3. Defined development and production inventory groups under webservers with Docker connection and /usr/bin/python3.
4. Recorded nine existing containers and created two Ubuntu 24.04 lab containers on loopback ports 8093 and 8094.
5. Bootstrapped Python using raw, which does not require remote Python.
6. Verified both nodes returned pong with changed=false.
7. Wrote standalone.yml targeting development: apt installs Nginx, copy deploys HTML, service ensures it is started.
8. Checked syntax, executed the playbook and verified HTTP content.

```bash
../Automation-Tools/.venv/bin/ansible-inventory --graph
../Automation-Tools/.venv/bin/ansible-playbook standalone.yml --syntax-check
../Automation-Tools/.venv/bin/ansible-playbook standalone.yml
curl -fsS -w '\nHTTP Status: %{http_code}\n' http://127.0.0.1:8093
```

## Actual Evidence

Observed on December 8, 2026:

```text
playbook: standalone.yml
dso-tap-ansible-dev : ok=4 changed=3 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
<h1>DSO-TAP Standalone Playbook</h1>
HTTP Status: 200
```

Gathering facts was ok; installation, page deployment and service startup changed. Production was not targeted.

## Lessons Learned

- Ansible does not require an Ansible agent; most modules need Python on the managed node.
- Inventory controls targeting; modules express desired package, file and service state.
- Syntax checks are useful but cannot replace runtime and HTTP verification.
- Docker connection provides a local simulation rather than SSH-based remote administration.

## How to Explain It to an Evaluator

I created an inventory and standalone playbook to automate Nginx installation, web page deployment and service management. After syntax validation, I executed it with zero failures and verified the correct page through HTTP 200.

## Problems and Limitations

The controller emitted a DSA cryptography deprecation warning without execution failure. The bootstrap log was incomplete for production, but subsequent ping verified both nodes. This lab uses local Docker containers and shared dependencies, not production servers. No dedicated CI pipeline or independent fresh rebuild was tested.

## Acceptance Assessment

PASS: syntax validation, successful server configuration and functional HTTP verification observed. Cleanup was performed after requirement 2.
