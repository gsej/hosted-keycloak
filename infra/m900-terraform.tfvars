# M900 (ThinkCentre) environment — NON-SECRET config. Committed.
# The Proxmox password comes from KeePassXC (proxmox-m900.root.password). Use the
# wrappers, ./plan-m900.sh / ./apply-m900.sh, which read it and select the `m900`
# workspace.

# --- Proxmox connection ---
proxmox_endpoint = "https://192.168.1.220:8006/"
proxmox_node     = "pvem900"

# The Ubuntu template is downloaded by Terraform (see template_url /
# template_datastore_id defaults in variables.tf); override only if needed.

# --- Container placement / sizing ---
datastore_id         = "local-lvm"
storage_datastore_id = "local-lvm"
cpu_cores            = 2
memory_mb            = 3072
data_size_gb         = 8

# LXC OS hostname, using the `-m900` per-host naming convention.
hostname = "hosted-keycloak-m900"

container_id = 110

# --- Networking (static so the Ansible inventory points at a known address) ---
# .250 extends the .220–.229 Proxmox/IaC block into its .250–.254 headroom (the
# block itself is full, and .230–.249 is the IoT block); see the
# ubiquiti-network repo's ip-allocation.md for the full allocation.
container_ip_cidr = "192.168.1.250/24"
container_gateway = "192.168.1.1"
dns_servers       = ["192.168.1.1"]

# --- Access ---
# SSH public key injected into the container's root account; Ansible connects
# with the matching private key. Lives in the repo (public key committed, private
# key gitignored). Path is relative to the infra/ working dir.
ssh_public_key_path = "../ansible/secrets/deploy_key.pub"
