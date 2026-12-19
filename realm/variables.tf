variable "keycloak_url" {
  description = "Keycloak's base URL on the LAN (the admin API is not public)"
  type        = string
  default     = "http://192.168.1.250:8080"
}

variable "keycloak_admin_username" {
  description = "Admin in the master realm (KC_BOOTSTRAP_ADMIN_USERNAME; keycloak_admin_username in the Ansible role)"
  type        = string
  default     = "admin"
}

variable "keycloak_admin_password" {
  description = "Its password (KC_BOOTSTRAP_ADMIN_PASSWORD). The wrappers read it from the KeePassXC entry hosted-keycloak.admin.password."
  type        = string
  sensitive   = true
}

variable "keycloak_gsej_initial_password" {
  description = "gsej's first password, temporary: Keycloak makes them change it at first login. Only used when the user is created. The wrappers read it from the KeePassXC entry hosted-keycloak.gsej.initial-password."
  type        = string
  sensitive   = true
}
