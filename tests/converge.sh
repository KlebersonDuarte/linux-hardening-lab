#!/usr/bin/env bash
# Converges the playbook twice inside a disposable Ubuntu 24.04 container and
# fails if the second run reports any change.
#
#   docker run --rm -v "$PWD:/src:ro" ubuntu:24.04 bash /src/tests/converge.sh
set -euo pipefail

src="${1:-/src}"
work="$(mktemp -d)"

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq python3 python3-venv python3-apt git sudo >/dev/null

python3 -m venv --system-site-packages /opt/ansible
# shellcheck disable=SC1091
. /opt/ansible/bin/activate
pip install -q "ansible-core>=2.16"

# A fresh clone keeps LF line endings and ignores untracked local files.
git -c safe.directory='*' clone -q "$src" "$work/lab"
cd "$work/lab"
export ANSIBLE_CONFIG="$PWD/ansible/ansible.cfg"

ansible-galaxy collection install -r ansible/requirements.yml >/dev/null

cd ansible
echo "== syntax check"
ansible-playbook site.yml --syntax-check

echo "== converge"
ansible-playbook site.yml

echo "== idempotence"
ansible-playbook site.yml | tee "$work/second-run.log"
if ! grep -Eq 'changed=0 +unreachable=0 +failed=0' "$work/second-run.log"; then
  echo "Idempotence check failed: the second run changed the system." >&2
  exit 1
fi
echo "Idempotence check passed."
