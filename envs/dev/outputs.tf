output "vpc_name" {
  description = "VPC network name."
  value       = module.vpc.name
}

output "subnets" {
  description = "Subnets and their secondary ranges."
  value       = module.subnets.subnets
}

output "nat_ip_addresses" {
  description = "Static NAT egress IPs (empty when auto-allocated)."
  value       = module.cloud_nat.nat_ip_addresses
}

output "gke_cluster_name" {
  description = "GKE cluster name."
  value       = module.gke.name
}

output "gke_location" {
  description = "GKE cluster location."
  value       = module.gke.location
}

output "gke_dns_endpoint" {
  description = "IAM-authenticated DNS endpoint of the control plane."
  value       = module.gke.dns_endpoint
}

output "gke_node_service_account" {
  description = "Node service account email."
  value       = module.gke.node_service_account
}

output "get_credentials_command" {
  description = "Run this to configure kubectl."
  value       = module.gke.get_credentials_command
}
