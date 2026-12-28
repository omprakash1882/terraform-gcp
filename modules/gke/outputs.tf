output "name" {
  description = "Cluster name."
  value       = google_container_cluster.this.name
}

output "id" {
  description = "Cluster ID."
  value       = google_container_cluster.this.id
}

output "location" {
  description = "Cluster location."
  value       = google_container_cluster.this.location
}

output "private_endpoint" {
  description = "Private IP of the control plane."
  value       = google_container_cluster.this.private_cluster_config[0].private_endpoint
}

output "dns_endpoint" {
  description = "DNS endpoint of the control plane (IAM-authenticated)."
  value       = google_container_cluster.this.control_plane_endpoints_config[0].dns_endpoint_config[0].endpoint
}

output "node_service_account" {
  description = "Email of the node service account."
  value       = google_service_account.nodes.email
}

output "node_pool_names" {
  description = "Names of the node pools."
  value       = [for p in google_container_node_pool.this : p.name]
}

output "get_credentials_command" {
  description = "Command to configure kubectl through the DNS endpoint."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.this.name} --location ${google_container_cluster.this.location} --project ${var.project_id} --dns-endpoint"
}
