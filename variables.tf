# Required Variables
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "existing_network_name" {
  description = "Name of the existing VPC network"
  type        = string
}

variable "existing_subnet_name" {
  description = "Name of the existing subnet"
  type        = string
}

# Optional Variables with Defaults
variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "instance_name" {
  description = "Name of the bastion instance"
  type        = string
  default     = "bastion-host"
}

variable "machine_type" {
  description = "Machine type for the bastion host"
  type        = string
  default     = "e2-small"
}

variable "image" {
  description = "OS image for the bastion host"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "disk_size" {
  description = "Boot disk size in GB"
  type        = number
  default     = 20
}

variable "disk_type" {
  description = "Boot disk type"
  type        = string
  default     = "pd-standard"
}

variable "enable_external_ip" {
  description = "Whether to assign an external IP to the bastion host"
  type        = bool
  default     = true
}

variable "bastion_ip_name" {
  description = "Name for the bastion external IP resource"
  type        = string
  default     = "bastion-external-ip"
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDR ranges allowed to SSH to the bastion"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "bastion_firewall_name" {
  description = "Prefix for firewall rule names"
  type        = string
  default     = "bastion"
}

variable "bastion_host_tag" {
  description = "Network tag for the bastion host"
  type        = string
  default     = "bastion-host"
}

variable "service_account_name" {
  description = "Name of the service account for the bastion host"
  type        = string
  default     = "bastion-sa"
}

variable "service_account_scopes" {
  description = "Scopes for the bastion service account"
  type        = list(string)
  default     = ["cloud-platform"]
}

variable "ssh_public_keys" {
  description = "List of SSH public keys for OS Login or metadata"
  type        = list(string)
  default     = []
}

variable "enable_os_login" {
  description = "Enable OS Login for more secure SSH access"
  type        = bool
  default     = true
}

variable "block_project_ssh_keys" {
  description = "Block project-wide SSH keys"
  type        = bool
  default     = true
}

variable "enable_iap" {
  description = "Enable IAP TCP forwarding"
  type        = bool
  default     = true
}

variable "iap_members" {
  description = "IAM members who can access the bastion via IAP"
  type        = string
  default     = "user:example@domain.com"
}

variable "create_internal_dns_record" {
  description = "Create internal DNS record for the bastion"
  type        = bool
  default     = false
}

variable "dns_record_name" {
  description = "Name for the internal DNS record"
  type        = string
  default     = "bastion"
}

variable "dns_zone_name" {
  description = "Name of the Cloud DNS zone for internal records"
  type        = string
  default     = ""
}

variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default = {
    environment = "prod"
    managed-by  = "terraform"
    purpose     = "bastion"
  }
}