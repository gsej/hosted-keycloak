output "issuer" {
  description = "The realm's OIDC issuer (the apps' Authority)"
  value       = "https://auth.gsej.co.uk/realms/${keycloak_realm.gsej.realm}"
}

output "account_console" {
  description = "Where users manage their own password and sessions"
  value       = "https://auth.gsej.co.uk/realms/${keycloak_realm.gsej.realm}/account/"
}
