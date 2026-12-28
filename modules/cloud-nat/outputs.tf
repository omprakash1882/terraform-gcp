output "router_name" {
  description = "Name of the Cloud Router."
  value       = google_compute_router.this.name
}

output "nat_name" {
  description = "Name of the Cloud NAT gateway."
  value       = google_compute_router_nat.this.name
}

output "nat_ip_addresses" {
  description = "Static egress IPs (empty when IPs are auto-allocated)."
  value       = google_compute_address.nat[*].address
}
