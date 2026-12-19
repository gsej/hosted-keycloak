#!/usr/bin/env bash
# Redeploy Keycloak (and its Postgres) to the M900 Proxmox LXC.
#
# Re-runs the Ansible playbook, which updates the box's clone to origin/master,
# rebuilds the Keycloak image, restarts the containers if anything changed, and
# waits for /health/ready (port 9000, on the box only).
# Idempotent. The Postgres data is on a separate mount and is not touched.
#
# Prerequisite: the code must already be pushed to origin/master — the box
# builds from its own clone, not this checkout.
# Extra args pass through to ansible-playbook, e.g. ./deploy.sh --check
#
# Prerequisite: KeePassXC unlocked. The Postgres and admin passwords come from its
# Secret Service, and the SSH deploy key from its SSH agent. See "Secrets" in
# README.md.
set -euo pipefail

KEEPASS_HINT="is KeePassXC unlocked, and is the entry in the homelab group?"

if ! KEYCLOAK_DB_PASSWORD="$(secret-tool lookup Title hosted-keycloak.postgres.keycloak.password)" || [[ -z "$KEYCLOAK_DB_PASSWORD" ]]; then
  echo "Couldn't read hosted-keycloak.postgres.keycloak.password from KeePassXC: $KEEPASS_HINT" >&2
  exit 1
fi
if ! KEYCLOAK_ADMIN_PASSWORD="$(secret-tool lookup Title hosted-keycloak.admin.password)" || [[ -z "$KEYCLOAK_ADMIN_PASSWORD" ]]; then
  echo "Couldn't read hosted-keycloak.admin.password from KeePassXC: $KEEPASS_HINT" >&2
  exit 1
fi
export KEYCLOAK_DB_PASSWORD KEYCLOAK_ADMIN_PASSWORD

cd "$(dirname "$0")/ansible"
ansible-playbook -i m900-inventory.ini site.yml "$@"
