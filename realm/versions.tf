terraform {
  required_version = ">= 1.5"

  required_providers {
    keycloak = {
      # The official provider (moved from mrparkers/keycloak in 2024).
      source  = "keycloak/keycloak"
      version = ">= 5.0"
    }
  }
}
