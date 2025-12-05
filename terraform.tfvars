# GCP Project Configuration
project_id = ""
region     = "us-central1"
zone       = "us-central1-a"

# Existing Network Configuration
existing_network_name = ""  # Replace with your existing VPC name
existing_subnet_name  = ""  # Replace with your existing subnet name

# Bastion Instance Configuration
instance_name = ""
machine_type  = "e2-small"
image         = "ubuntu-os-cloud/ubuntu-2204-lts"
disk_size     = 20
disk_type     = "pd-standard"

# Network Security
enable_external_ip = true
bastion_ip_name    = "company-bastion-ip"
allowed_ssh_cidrs  = ["203.0.113.1/32", "192.0.2.0/24"]  # Restrict to your IP ranges

# Firewall Configuration
bastion_firewall_name = "company-bastion"
bastion_host_tag      = "bastion-host"

# Service Account & IAM
service_account_name = "bastion-service-account"
service_account_scopes = ["cloud-platform"]

# SSH Configuration
enable_os_login         = true
block_project_ssh_keys  = true
ssh_public_keys = [
  "ssh-rsa AAAAB3NzaC1yc2E... user@example.com",
  # Add your actual SSH public keys here
]

# IAP Configuration
enable_iap = true
iap_members = "user:admin@your-company.com"  # Replace with actual user/group

# DNS Configuration (Optional)
create_internal_dns_record = false
dns_record_name           = "bastion"
dns_zone_name             = "your-internal-zone"  # Replace with your DNS zone name

# Labels
labels = {
  environment = "production"
  managed-by  = "terraform"
  team        = "devops"
  project     = "bastion-host"
}