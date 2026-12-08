# Automation Tools

## Demonstration Requirement

Demonstrate ability/document experience using an infrastructure automation tool

**Assessment: PASS — hands-on checkpoint 11/11.**

## Quick Navigation & Live Evidence

- [Third-Grade Analogy](#third-grade-analogy)
- [Steps Taken](#steps-taken)
- [Actual Evidence](#actual-evidence)
- [Lessons Learned](#lessons-learned)
- [How to Explain It](#how-to-explain-it)
- [Playbook](playbook.yml) | [Inventory](inventory.ini) | [Template](templates/index.html.j2)
- [Ansible configuration](ansible.cfg) | [Python dependencies](requirements.txt) | [Collection dependencies](requirements.yml) | [Ignore rules](.gitignore)
- [Pull request #9](https://github.com/winniechia/DSO-TAP/pull/9) | [Implementation commit](https://github.com/winniechia/DSO-TAP/commit/0b075ba) | [Merge commit](https://github.com/winniechia/DSO-TAP/commit/120845d)
- CI workflow, run records, dynamic status badge, automated test suite and container registry: N/A for this local lab.

## Third-Grade Analogy

A principal gives an automated assistant an instruction book and a list of classrooms. The assistant installs equipment and arranges each classroom according to the instructions. On a second visit, everything is correct, so nothing needs to change. If someone moves the desks in one classroom, the assistant restores only that classroom on the next visit.

| Technical term | Classroom analogy |
|---|---|
| Ansible | Automated assistant |
| Control node | Management office |
| Managed node | Classroom |
| Inventory | Classroom list |
| Playbook | Instruction book |
| Task | Individual instruction |
| Module | Specialized tool |
| Jinja2 template | Reusable classroom sign |
| Desired state | Required arrangement |
| Actual state | Current arrangement |
| Idempotency | No changes when already correct |
| Configuration drift | Unexpected furniture movement |
| Remediation | Restore the correct arrangement |

## Environment and Architecture

Windows with Ubuntu WSL2, Docker Desktop 4.79.0 (Docker client/server 29.5.3), Python 3.14.4, Ansible Core 2.22.1, community.docker 5.4.1. The WSL control node manages two Ubuntu 24.04 containers using the Docker connection plugin, not SSH. Each container runs Nginx with a host-specific HTML page. Published ports are bound to loopback (8091 and 8092). Containers use the default Docker bridge and run as root; this is a local demonstration, not a production isolation design.

## Steps Taken

Run commands from this directory in the cloned repository unless otherwise noted. The commands below consolidate the observed lab steps into a rebuild guide; the consolidated sequence has not been independently rerun.

### 1. Prepare isolated dependencies

Ansible was initially unavailable. A project-local virtual environment was created and ansible-core installed. The installed Python packages were captured with pip freeze. For a rebuild, use the committed dependency files:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-galaxy collection install -r requirements.yml -p ./collections
.venv/bin/ansible --version
.venv/bin/ansible-config dump --only-changed
docker version
```

The configuration points Ansible to the local inventory and collection directory. The ignore file excludes installed dependencies and Python cache files.

### 2. Create dedicated managed nodes

Inspect existing containers first; do not overwrite existing names or use occupied ports.

```bash
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
docker run -d --name dso-tap-ansible-node1 -p 127.0.0.1:8091:80 ubuntu:24.04 sleep infinity
docker run -d --name dso-tap-ansible-node2 -p 127.0.0.1:8092:80 ubuntu:24.04 sleep infinity
.venv/bin/ansible-inventory --graph
```

The inventory groups both nodes under webservers and specifies community.docker.docker and /usr/bin/python3. The Ubuntu tag is mutable, not digest-pinned.

### 3. Bootstrap and verify connectivity

```bash
.venv/bin/ansible webservers -m ansible.builtin.raw -a 'command -v python3 || (apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y python3)'
.venv/bin/ansible webservers -m ansible.builtin.ping
```

The raw module can bootstrap Python before normal Python-dependent modules are available. Both nodes subsequently returned SUCCESS, changed=false and pong. This is an Ansible connectivity test, not ICMP ping.

### 4. Configure and validate the playbook

The playbook gathers facts, installs Nginx with the apt module (state present, cache validity 3600 seconds), deploys the Jinja2 template with root ownership and mode 0644, and ensures Nginx is started using the service module. The template uses inventory_hostname to customize each page.

```bash
.venv/bin/ansible-playbook playbook.yml --syntax-check
.venv/bin/ansible-playbook playbook.yml
curl -fsS -w '\nHTTP Status: %{http_code}\n' http://127.0.0.1:8091
curl -fsS -w '\nHTTP Status: %{http_code}\n' http://127.0.0.1:8092
```

Syntax validation succeeded. Both nodes reported four successful tasks and three changes, and both HTTP endpoints returned 200 with the correct server name and desired-state message.

### 5. Demonstrate idempotency

```bash
.venv/bin/ansible-playbook playbook.yml
```

Both nodes reported ok=4, changed=0, unreachable=0, failed=0.

### 6. Introduce and remediate configuration drift

```bash
docker exec dso-tap-ansible-node1 sh -c 'echo "CONFIGURATION DRIFT - Manual Change" > /var/www/html/index.html'
curl -fsS http://127.0.0.1:8091
.venv/bin/ansible-playbook playbook.yml
curl -fsS -w '\nHTTP Status: %{http_code}\n' http://127.0.0.1:8091
curl -fsS -w '\nHTTP Status: %{http_code}\n' http://127.0.0.1:8092
```

The manual change was visible over HTTP. The same playbook changed only the template task on node 1. Node 2 reported zero changes. Both endpoints then returned HTTP 200 with restored managed content.

### 7. Clean up and publish

```bash
docker rm -f dso-tap-ansible-node1 dso-tap-ansible-node2
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
git status -sb
```

All nine original containers remained (two running, seven stopped); only the two lab containers were removed. Existing application functionality was not separately tested. Local dependencies and the Ubuntu image were retained. Seven implementation files were committed on automation/ansible, pushed, and merged through PR #9. Local and remote feature branches were deleted, and main was verified clean and synchronized at 120845d before documentation publication.

## Actual Evidence

Observed terminal results, summarized from the hands-on session rather than independently archived raw logs.

| Execution | Node 1 | Node 2 |
|---|---|---|
| Initial playbook | ok=4 changed=3 | ok=4 changed=3 |
| Initial HTTP | 200 | 200 |
| Idempotency | ok=4 changed=0 | ok=4 changed=0 |
| Manual drift | Drift message visible | Not manually modified |
| Remediation | ok=4 changed=1 | ok=4 changed=0 |
| Final HTTP | 200, correct content | 200, correct content |

All three playbook executions reported zero failed and unreachable hosts/tasks in their recaps, with zero skipped, rescued and ignored tasks. Both final pages contained Managed by Ansible, the respective inventory hostname, and Desired State: Configured.

| Hands-on objective | Result |
|---|---|
| Infrastructure automation across two nodes | PASS |
| Inventory management | PASS |
| Automated software installation | PASS |
| Template deployment | PASS |
| Service management | PASS |
| Initial HTTP verification | PASS |
| Idempotency | PASS |
| Configuration drift reproduction | PASS |
| Selective remediation | PASS |
| Final HTTP verification | PASS |
| Resource cleanup | PASS |

## Problems Encountered

| Problem | Resolution and lesson |
|---|---|
| Ansible command not found | Installed in a project-local virtual environment. |
| Docker initially unavailable in WSL | Docker connectivity was subsequently verified with docker version. Exact original cause was not established. |
| Python prerequisite on managed nodes | Bootstrapped using raw; both subsequent Ansible ping tests passed. |
| Collection path warning | Configured the project-local collection path and verified the effective configuration. |
| DSA cryptography deprecation warning | Persisted during successful playbook executions; not treated as a resolved dependency issue. |
| Callback deprecation warnings | Observed during configuration inspection; no execution failure attributed to them. |

## Lessons Learned

- One playbook can configure multiple managed nodes consistently.
- Configuration as code supports version control and repeatable setup.
- Inventory groups define management targets; templates generate host-specific content.
- Declarative module parameters express desired state rather than requiring every manual operation.
- Idempotency avoids unnecessary changes when targets already match the desired state.
- Configuration drift can be corrected selectively by rerunning the same playbook.
- Ansible does not require a persistent Ansible agent on managed nodes; this lab uses Docker connectivity and target Python.
- Pinned tool dependencies improve reproducibility but do not freeze all OS packages or images.
- Dedicated test resources and explicit cleanup protect existing workloads.

## Terraform vs. Ansible

| Feature | Terraform | Ansible |
|---|---|---|
| Typical focus | Infrastructure provisioning | Configuration management |
| Language | HCL | YAML playbooks |
| Target definition | Resources and providers | Inventory |
| State | Terraform state | Modules inspect target state |
| Example | Create an EC2 instance | Install and configure Nginx |
| Analogy | Build classrooms | Arrange classrooms |

Their capabilities overlap; they can complement each other.

## How to Explain It

I demonstrated infrastructure automation using Ansible by configuring two Ubuntu managed nodes from a single control node. I created an inventory, playbook and reusable Jinja2 template to automate Nginx installation, web page configuration and service management. Both servers returned HTTP 200. A second execution made zero changes, demonstrating idempotency. I deliberately introduced configuration drift on one node and reran the same playbook, which restored only the affected configuration. I verified both endpoints, removed the temporary containers and published the implementation through a GitHub pull request.

## Scope and Limitations

This is a local Docker-based demonstration, not production infrastructure. No SSH, AWS provisioning, CI/CD integration, continuous monitoring or automatic remediation trigger was implemented. Remediation required a manual playbook invocation. The observed idempotency applies to the tested configuration and execution conditions. Raw execution logs were not independently archived; the evidence above records observed terminal results. No independent production security or billing audit was performed.

**Demonstration requirement: PASS.**
