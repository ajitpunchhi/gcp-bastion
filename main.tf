# Data source for existing network
data "google_compute_network" "existing_network" {
  name = var.existing_network_name
}

# Data source for existing subnet
data "google_compute_subnetwork" "existing_subnet" {
  name   = var.existing_subnet_name
  region = var.region
}

# Create firewall rule for SSH access in existing network
resource "google_compute_firewall" "bastion_ssh" {
  name    = "${var.bastion_firewall_name}-ssh"
  network = data.google_compute_network.existing_network.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = [var.bastion_host_tag]
}

# Create firewall rule for IAP tunneling (required for OS Login)
resource "google_compute_firewall" "bastion_iap" {
  name    = "${var.bastion_firewall_name}-iap"
  network = data.google_compute_network.existing_network.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"] # IAP TCP forwarding range
  target_tags   = [var.bastion_host_tag]
}

# Create static external IP
resource "google_compute_address" "bastion_ip" {
  count   = var.enable_external_ip ? 1 : 0
  name    = var.bastion_ip_name
  region  = var.region
  project = var.project_id
}

# Service account for the bastion host
resource "google_service_account" "bastion_sa" {
  account_id   = var.service_account_name
  display_name = "Bastion Host Service Account"
  project      = var.project_id
}

# IAM role for OS Login
resource "google_project_iam_member" "bastion_os_login" {
  project = var.project_id
  role    = "roles/compute.osLogin"
  member  = "serviceAccount:${google_service_account.bastion_sa.email}"
}

# IAM role for logging
resource "google_project_iam_member" "bastion_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.bastion_sa.email}"
}

# IAM role for monitoring
resource "google_project_iam_member" "bastion_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.bastion_sa.email}"
}

# Create the bastion host instance
resource "google_compute_instance" "bastion" {
  name         = var.instance_name
  machine_type = var.machine_type
  zone         = var.zone
  project      = var.project_id

  tags = [var.bastion_host_tag]

  boot_disk {
    initialize_params {
      image = var.image
      size  = var.disk_size
      type  = var.disk_type
    }
  }

  network_interface {
    subnetwork = data.google_compute_subnetwork.existing_subnet.self_link
    
    dynamic "access_config" {
      for_each = var.enable_external_ip ? [1] : []
      content {
        nat_ip = google_compute_address.bastion_ip[0].address
      }
    }
  }

  service_account {
    email  = google_service_account.bastion_sa.email
    scopes = var.service_account_scopes
  }

  metadata = {
    enable-oslogin = var.enable_os_login ? "TRUE" : "FALSE"
    block-project-ssh-keys = var.block_project_ssh_keys ? "TRUE" : "FALSE"
  }

  # metadata_startup_script = templatefile("${path.module}/scripts/startup-script.sh", {
  #   custom_ssh_keys = join("\n", [for key in var.ssh_public_keys : key])
  #   enable_os_login = var.enable_os_login
  # })

  labels = var.labels

  lifecycle {
    ignore_changes = [
      metadata["ssh-keys"]
    ]
  }
}

# IAP TCP forwarding setup
resource "google_iap_tunnel_instance_iam_member" "bastion_iap" {
  count = var.enable_iap ? 1 : 0
  
  project  = var.project_id
  zone     = var.zone
  instance = google_compute_instance.bastion.name
  role     = "roles/iap.tunnelResourceAccessor"
  member   = var.iap_members
}

# Optional: Internal DNS record for the bastion host
resource "google_dns_record_set" "bastion_dns" {
  count = var.create_internal_dns_record ? 1 : 0

  name = "${var.dns_record_name}.${var.dns_zone_name}."
  type = "A"
  ttl  = 300

  managed_zone = var.dns_zone_name

  rrdatas = [google_compute_instance.bastion.network_interface[0].network_ip]

  project = var.project_id
}