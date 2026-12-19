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
set -euo pipefail

cd "$(dirname "$0")/ansible"
ansible-playbook -i m900-inventory.ini site.yml "$@"
