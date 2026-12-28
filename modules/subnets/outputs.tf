output "subnets" {
  description = "Created subnets keyed by name."
  value = {
    for k, s in google_compute_subnetwork.this : k => {
      id               = s.id
      name             = s.name
      self_link        = s.self_link
      region           = s.region
      cidr             = s.ip_cidr_range
      secondary_ranges = { for r in s.secondary_ip_range : r.range_name => r.ip_cidr_range }
    }
  }
}

output "self_links" {
  description = "Subnet self links keyed by name."
  value       = { for k, s in google_compute_subnetwork.this : k => s.self_link }
}
