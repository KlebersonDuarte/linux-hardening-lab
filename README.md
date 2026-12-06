# linux-hardening-lab

An Ansible project that hardens an Ubuntu server and is safe to practice on. It
is designed around two targets: a throwaway **Docker container** for fast,
repeatable testing, and a real **Hyper-V virtual machine** for the full control
set. A single variable, `lab_in_container`, switches off the tasks that cannot
run inside an unprivileged container (ufw, the auditd service, privileged
sysctl reloads), so the same playbook applies cleanly to both.

## Roles

| Role | What it does |
|------|--------------|
| `common` | Base packages, timezone, unattended security upgrades. |
| `users` | Key-only admin account and its sudo access. |
| `ssh_hardening` | OpenSSH drop-in: no root login, no passwords, strong algorithms. |
| `firewall` | Default-deny ufw allowing only required inbound ports. |
| `fail2ban` | fail2ban with an sshd jail. |
| `kernel_hardening` | Network, kernel and filesystem sysctl hardening. |
| `auditd` | auditd with watches on sensitive files and privileged commands. |
| `docker` | Docker engine with a hardened daemon configuration. |
| `reverse_proxy` | Nginx reverse proxy with self-signed TLS and security headers. |

## Requirements

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

## Run against the container profile (local)

The Docker inventory targets the control host itself over a local connection
with `lab_in_container: true`:

```bash
cd ansible
ansible-playbook -i inventories/docker/hosts.yml site.yml --syntax-check
ansible-playbook -i inventories/docker/hosts.yml site.yml --check --diff
ansible-playbook -i inventories/docker/hosts.yml site.yml
```

## Run against the Hyper-V virtual machine

Edit `ansible/inventories/hyperv/hosts.yml` with the VM address and admin user,
drop the admin public key at `ansible/roles/users/files/admin_authorized_key.pub`,
then run with `lab_in_container: false` (set in that inventory):

```bash
cd ansible
ansible-playbook -i inventories/hyperv/hosts.yml site.yml
```

## Configuration

All tunables live in `ansible/group_vars/all.yml`: the admin account, SSH policy
and algorithms, allowed firewall ports, fail2ban thresholds and the reverse
proxy server name and certificate paths. Override them per inventory as needed.

Run a single area with tags, for example `--tags ssh,firewall`.

## Safety notes

- No secrets are committed. The admin **public** key is supplied locally; the
  playbook installs it only when the file is present.
- Tasks that need a real kernel or init system are guarded by `lab_in_container`
  so a container test run never fails on them.

## License

MIT — see [LICENSE](LICENSE).
