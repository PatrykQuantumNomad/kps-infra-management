/**
 * Outputs for Bastion Host Compute VM module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "bastion_name" {
  description = "Name of the bastion host"
  value       = module.bastion.name
}

output "bastion_zone" {
  description = "Location of bastion host"
  value       = module.bastion.zone
}

output "bastion_ip" {
  description = "IP of the Bastion host Compute VM"
  value       = module.bastion.internal_ip
}

output "bastion_ssh_command" {
  description = "gcloud command to ssh and port forward to the bastion host command"
  value       = format("gcloud compute ssh %s --tunnel-through-iap --project %s --zone %s -- -T -L8888:127.0.0.1:8888 -f tail -f /dev/null", module.bastion.name, var.project_id, module.bastion.zone)
}

output "bastion_ssh" {
  description = "gcloud command to ssh"
  value       = format("gcloud compute ssh %s --tunnel-through-iap --project %s --zone %s", module.bastion.name, var.project_id, module.bastion.zone)
}

output "bastion_kubectl_command" {
  description = "kubectl command using the local proxy once the bastion_ssh command is running"
  value       = "HTTPS_PROXY=localhost:8888 kubectl get pods --all-namespaces"
}

output "cloud_build_ssh_key_secret_id" {
  description = "Id of the Google Cloud secret that contains the SSH key to be used by Cloud Build."
  value = google_secret_manager_secret.ssh_key.id
}
