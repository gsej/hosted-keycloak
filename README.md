# hosted-keycloak

A self-hosted [Keycloak](https://www.keycloak.org/) identity provider for the home
apps. me-logger is the first app to sign in through it, then me-glipper and
me-tracker. Users log in at `https://auth.gsej.co.uk`, and the apps use OpenID
Connect (OIDC) against the **`gsej`** realm.

| | |
|---|---|
| Host | M900 Proxmox, LXC **110** `hosted-keycloak-m900` @ **192.168.1.250** |
| Public URL | `https://auth.gsej.co.uk` (through `hosted-caddy`, Caddy on `.227`) |
| OIDC issuer | `https://auth.gsej.co.uk/realms/gsej` |
| Admin console | `http://192.168.1.250:8080/admin/` (**LAN only**) |
| Software | Keycloak 26.8.2 + Postgres 17, in Docker |

## Layout

| Path | What |
|---|---|
| `infra/` | Terraform (bpg/proxmox, `m900` workspace): the LXC, plus an 8 GB volume for Postgres at `/opt/hosted-keycloak-data/postgres` |
| `ansible/` | Installs Docker, clones this repo, delivers `.env`, builds and starts the stack, waits for `/health/ready` |
| `docker-compose.yml`, `code/keycloak/Dockerfile` | Postgres + Keycloak (pre-built with `kc.sh build`, run with `start --optimized`) |
| `realm/` | A **separate** Terraform setup (`keycloak/keycloak` provider) for what's inside Keycloak: the `gsej` realm and its users (later, the apps' clients) |

`infra/` and `realm/` are separate because the Keycloak provider can only connect
once Keycloak is running.

## What's public

hosted-caddy routes only the paths Keycloak's
[reverse proxy guide](https://www.keycloak.org/server/reverseproxy) lists as
public: `/realms/*` (except `/realms/master/*`, the admin realm), `/resources/*`
and `/.well-known/*`. Everything else, including `/admin`, gets a 404. The admin
console and admin API are reached directly on the LAN at `.250:8080`. Keycloak
trusts `X-Forwarded-*` headers only from `.227`.

## Secrets

| Secret | Where | Used by |
|---|---|---|
| Deploy key | KeePassXC entry `hosted-keycloak.deploy-key`, served by its SSH agent (`ansible/secrets/deploy_key.pub` is committed) | Terraform (injects the public key), Ansible |
| Postgres password, first admin login | `ansible/secrets/.env` (gitignored; copy `env.sample`) | Both containers |
| `TF_VAR_proxmox_m900_password` | `~/.config/homelab/secrets.env` | `infra/` |
| `TF_VAR_keycloak_admin_password` | `~/.config/homelab/secrets.env` | `realm/`: must equal `KC_BOOTSTRAP_ADMIN_PASSWORD` |
| `TF_VAR_keycloak_gsej_initial_password` | `~/.config/homelab/secrets.env` | `realm/`: gsej's first password, which must be changed at first login |

The master copy of each is in Dashlane. `realm/`'s Terraform state is local and
gitignored: it holds gsej's initial password (temporary), and later the apps'
client secrets.

The bootstrap admin is created only on Keycloak's **first** start. Changing
`KC_BOOTSTRAP_ADMIN_*` afterwards changes nothing: change the password in the
admin console instead, then update `secrets.env` and Dashlane.

## First build

1. `cp ansible/secrets/env.sample ansible/secrets/.env` and fill it in. Add the
   two `TF_VAR_keycloak_*` lines to `~/.config/homelab/secrets.env`.
2. `infra/plan-m900.sh`, then `infra/apply-m900.sh`: creates the LXC.
3. Push this repo, then `./deploy.sh`: installs Docker and starts Keycloak.
4. `realm/plan.sh`, then `realm/apply.sh`: creates the `gsej` realm and user.
5. Add the `auth.gsej.co.uk` block to `hosted-caddy` and deploy it (needs the DNS
   A record `auth` → the home IP, DNS only).
6. Check from outside the LAN:
   `https://auth.gsej.co.uk/realms/gsej/.well-known/openid-configuration`.
7. Sign in at `https://auth.gsej.co.uk/realms/gsej/account/` as `gsej` and set a
   real password.

## Day to day

- **Redeploy** (after pushing): `./deploy.sh` (`./deploy.sh --check` for a dry run).
- **Realm changes:** edit `realm/*.tf`, then `realm/plan.sh` and `realm/apply.sh`.
  Change the realm through Terraform, not the admin console, or the next apply
  undoes it.
- **Upgrading Keycloak:** change `KEYCLOAK_VERSION` in `code/keycloak/Dockerfile`,
  read the upgrade notes for every version in between, back up first, then
  deploy.

## Backups

The Postgres volume has `backup = true`, so the proxmox repo's `backup-full.sh`
(vzdump) includes it.
