project_id  = "project-b7ee0284-a32d-48c6-8bc"
environment = "dev"
region      = "us-central1"

labels = {
  team = "platform"
}

network_cidrs = {
  nodes    = "10.10.0.0/22"
  pods     = "10.11.0.0/17"
  services = "10.12.0.0/22"
  master   = "172.16.0.0/28"
}

nat_ip_count     = 0 # auto-allocated egress IPs
enable_flow_logs = false

# Zonal cluster: cheapest option (one zonal cluster per billing account has no management fee).
gke_location                = "us-central1-a"
gke_release_channel         = "REGULAR"
gke_deletion_protection     = false
gke_enable_private_endpoint = true

gke_node_pools = {
  default = {
    machine_type = "e2-standard-2"
    min_count    = 1
    max_count    = 3
    disk_size_gb = 50
    spot         = true
  }
}
