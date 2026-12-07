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

## Converge and idempotence

`tests/converge.sh` installs Ansible in a disposable Ubuntu 24.04 container,
applies the playbook, then applies it again and fails if the second run
reports any change. CI runs the same script; locally:

```bash
docker run --rm -v "$PWD:/src:ro" ubuntu:24.04 bash /src/tests/converge.sh
```

The Docker inventory sets `lab_in_container: true`, which skips the steps that
need systemd or a real kernel (service management and the firewall). Run the playbook
against the Hyper-V VM with `lab_in_container: false` to exercise those too.
