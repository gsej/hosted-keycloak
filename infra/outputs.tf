output "container_id" {
  description = "VMID of the Keycloak container"
  value       = proxmox_virtual_environment_container.keycloak.vm_id
}

output "container_ip" {
  description = "IPv4 address of the container"
  value       = local.container_ip
}

output "admin_console_url" {
  description = "Keycloak admin console (LAN only)"
  value       = "http://${local.container_ip}:8080/admin/"
}
