output "id" {
  description = "ID of the VPC network."
  value       = google_compute_network.this.id
}

output "name" {
  description = "Name of the VPC network."
  value       = google_compute_network.this.name
}

output "self_link" {
  description = "Self link of the VPC network."
  value       = google_compute_network.this.self_link
}

output "firewall_rule_names" {
  description = "Names of the firewall rules created."
  value       = [for r in google_compute_firewall.this : r.name]
}
