project_id  = "project-b7ee0284-a32d-48c6-8bc"
environment = "prod"
region      = "us-central1"

labels = {
  team = "platform"
}

network_cidrs = {
  nodes    = "10.30.0.0/20"
  pods     = "10.31.0.0/16"
  services = "10.32.0.0/20"
  master   = "172.16.0.32/28"
}

nat_ip_count     = 2 # static egress IPs for partner allow-lists
enable_flow_logs = true

# Regional cluster: HA control plane across 3 zones.
gke_location                = "us-central1"
gke_release_channel         = "STABLE"
gke_deletion_protection     = true
gke_enable_private_endpoint = true

gke_node_pools = {
  default = {
    machine_type = "e2-standard-4"
    min_count    = 1 # per zone -> 3 nodes minimum
    max_count    = 5
    disk_size_gb = 100
  }
}
