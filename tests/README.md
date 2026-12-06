# Tests

Validation runs in CI (`.github/workflows/ci.yml`) and can be reproduced
locally.

## Static checks

```bash
pip install "ansible-core>=2.16" ansible-lint yamllint
ansible-galaxy collection install -r ansible/requirements.yml
yamllint .
ansible-lint
```

## Syntax and container check-mode

The Docker inventory targets the local host with `lab_in_container: true`, so
the playbook can be parsed and dry-run without a remote machine:

```bash
cd ansible
ansible-playbook -i inventories/docker/hosts.yml site.yml --syntax-check
ansible-playbook -i inventories/docker/hosts.yml site.yml --check --diff
```

For a full converge, run the same playbook without `--check` inside a
systemd-enabled Ubuntu 24.04 container (or the Hyper-V VM with
`lab_in_container: false`).
