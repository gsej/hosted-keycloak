#!/usr/bin/env bash
# Terraform apply for the gsej realm in Keycloak. Keycloak must be running
# (infra apply, then ../deploy.sh) before this can connect.
# Extra args pass through, e.g. ./apply.sh -target=keycloak_realm.gsej
set -euo pipefail
cd "$(dirname "$0")"
# The admin password and gsej's first password live outside the repo; the master
# copies are in Dashlane.
SECRETS_FILE="$HOME/.config/homelab/secrets.env"
if [[ ! -r "$SECRETS_FILE" ]]; then
  echo "Missing $SECRETS_FILE" >&2
  exit 1
fi
source "$SECRETS_FILE"
for v in TF_VAR_keycloak_admin_password TF_VAR_keycloak_gsej_initial_password; do
  if [[ -z "${!v:-}" ]]; then
    echo "$SECRETS_FILE doesn't set $v" >&2
    exit 1
  fi
  export "$v"
done
terraform init -input=false >/dev/null
terraform apply "$@"
