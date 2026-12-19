#!/usr/bin/env bash
# Terraform apply for the gsej realm in Keycloak. Keycloak must be running
# (infra apply, then ../deploy.sh) before this can connect.
# Extra args pass through, e.g. ./apply.sh -target=keycloak_realm.gsej
set -euo pipefail
cd "$(dirname "$0")"
# The admin password and gsej's first password come from KeePassXC (Secret
# Service); it must be unlocked.
KEEPASS_HINT="is KeePassXC unlocked, and is the entry in the homelab group?"
if ! TF_VAR_keycloak_admin_password="$(secret-tool lookup Title hosted-keycloak.admin.password)" || [[ -z "$TF_VAR_keycloak_admin_password" ]]; then
  echo "Couldn't read hosted-keycloak.admin.password from KeePassXC: $KEEPASS_HINT" >&2
  exit 1
fi
if ! TF_VAR_keycloak_gsej_initial_password="$(secret-tool lookup Title hosted-keycloak.gsej.initial-password)" || [[ -z "$TF_VAR_keycloak_gsej_initial_password" ]]; then
  echo "Couldn't read hosted-keycloak.gsej.initial-password from KeePassXC: $KEEPASS_HINT" >&2
  exit 1
fi
export TF_VAR_keycloak_admin_password TF_VAR_keycloak_gsej_initial_password
terraform init -input=false >/dev/null
terraform apply "$@"
