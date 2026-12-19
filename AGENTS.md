# AGENTS.md

Guidance for working in this repo. Setup, secrets and deploy steps are in
`README.md`.

## What this is

IaC for a self-hosted Keycloak on the M900 Proxmox box: LXC 110
`hosted-keycloak-m900` at `192.168.1.250`, public at `https://auth.gsej.co.uk`
through `../hosted-caddy`. It is the identity provider for the home apps
(`../me-logger` first, then `../me-glipper` and `../me-tracker`), via the `gsej`
realm. Same pattern as `../me-logger`'s `infra/` and `ansible/`; `realm/` is a
second Terraform setup for Keycloak's own configuration.

## Rules

- **Never print secrets:** values from `secret-tool` (KeePassXC),
  `ansible/secrets/.env`, `~/.config/homelab/secrets.env`, any Terraform state,
  or `.env` on the box.
- **Keep images pinned:** `KEYCLOAK_VERSION` in `code/keycloak/Dockerfile` and the
  Postgres major in `docker-compose.yml`. A Postgres major upgrade needs a dump
  and restore.
- **Configure Keycloak through `realm/`**, not by hand in the admin console:
  manual changes to managed resources are undone by the next apply.
- **Keep the admin paths private.** hosted-caddy must only route `/realms/*` (not
  `/realms/master/*`), `/resources/*` and `/.well-known/*`.
- Applying Terraform (`infra/` or `realm/`), running the playbook, or deploying
  hosted-caddy needs the user's go-ahead each time, separate from approval to
  change the repo.

## Related repos

- `../hosted-caddy`: the `auth.gsej.co.uk` Caddy block.
- `../proxmox`: host-level config and backups (`backup-full.sh`).
- `../ubiquiti-network`: `ip-allocation.md` (`.250`) and `public-services.md`.
