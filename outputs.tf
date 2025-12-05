output "bastion_external_ip" {
  description = "External IP address of the bastion host"
  value       = var.enable_external_ip ? google_compute_instance.bastion.network_interface[0].access_config[0].nat_ip : "No external IP configured"
}

output "bastion_internal_ip" {
  description = "Internal IP address of the bastion host"
  value       = google_compute_instance.bastion.network_interface[0].network_ip
}

output "bastion_network" {
  description = "Name of the network where bastion is deployed"
  value       = data.google_compute_network.existing_network.name
}

output "bastion_subnet" {
  description = "Name of the subnet where bastion is deployed"
  value       = data.google_compute_subnetwork.existing_subnet.name
}

output "bastion_service_account" {
  description = "Email of the bastion service account"
  value       = google_service_account.bastion_sa.email
}

output "bastion_firewall_rules" {
  description = "Names of created firewall rules"
  value = [
    google_compute_firewall.bastion_ssh.name,
    google_compute_firewall.bastion_iap.name
  ]
}

output "ssh_command_external" {
  description = "SSH command to connect via external IP"
  value       = var.enable_external_ip ? "ssh ${var.enable_os_login ? "$(gcloud compute os-login ssh-keys list --format='value(key)')" : "your_username"}@${google_compute_instance.bastion.network_interface[0].access_config[0].nat_ip}" : "External IP disabled"
}

output "ssh_command_iap" {
  description = "SSH command to connect via IAP"
  value       = "gcloud compute ssh ${google_compute_instance.bastion.name} --zone ${var.zone} --project ${var.project_id} --tunnel-through-iap"
}

output "internal_dns_record" {
  description = "Internal DNS record for the bastion host"
  value       = var.create_internal_dns_record ? "${var.dns_record_name}.${var.dns_zone_name}" : "Internal DNS not configured"
}

output "bastion_instance_id" {
  description = "Instance ID of the bastion host"
  value       = google_compute_instance.bastion.instance_id
}

output "bastion_self_link" {
  description = "Self link of the bastion instance"
  value       = google_compute_instance.bastion.self_link
}