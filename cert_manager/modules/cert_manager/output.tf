output "cluster_issuer" {
  value       = var.cluster_issuer_name
  description = "Name of ClusterIssuer"
}

output "self_signed_cluster_issuer" {
  value       = var.self_signed_cluster_issuer_name
  description = "Name of Self-signed ClusterIssuer"
}
