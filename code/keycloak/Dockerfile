# Keycloak, pre-built for Postgres so it can start with `start --optimized`
# (the production pattern in https://www.keycloak.org/server/containers).
#
# Options set here are build-time: changing them needs a rebuild, which
# deploy.sh does every time. Runtime options (hostname, proxy, DB URL and
# credentials) are set in docker-compose.yml and the .env file.
#
# Keep the version pinned. To upgrade, change it here, read the upgrade notes
# for every version in between, back up the Postgres volume, then deploy.
ARG KEYCLOAK_VERSION=26.8.2

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION} AS builder

ENV KC_DB=postgres
# /health/ready etc., on the management port (9000). Ansible waits on it.
ENV KC_HEALTH_ENABLED=true

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}
COPY --from=builder /opt/keycloak/ /opt/keycloak/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
