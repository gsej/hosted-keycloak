# Talks to Keycloak's admin API directly on the LAN (hosted-caddy doesn't route the
# admin paths), logging in to the `master` realm as the bootstrap admin.
provider "keycloak" {
  url       = var.keycloak_url
  realm     = "master"
  client_id = "admin-cli"
  username  = var.keycloak_admin_username
  password  = var.keycloak_admin_password
}
