project_id  = "project-b7ee0284-a32d-48c6-8bc"
environment = "staging"
region      = "us-central1"

labels = {
  team = "platform"
}

network_cidrs = {
  nodes    = "10.20.0.0/22"
  pods     = "10.21.0.0/17"
  services = "10.22.0.0/22"
  master   = "172.16.0.16/28"
}

nat_ip_count     = 0
enable_flow_logs = true

# Regional cluster to mirror prod topology, with smaller nodes.
gke_location                = "us-central1"
gke_release_channel         = "REGULAR"
gke_deletion_protection     = false
gke_enable_private_endpoint = true

gke_node_pools = {
  default = {
    machine_type = "e2-standard-2"
    min_count    = 1 # per zone -> 3 nodes minimum
    max_count    = 2
    disk_size_gb = 50
  }
}
