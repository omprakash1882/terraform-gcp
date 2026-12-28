locals {
  prefix      = var.environment
  subnet_name = "${local.prefix}-gke-${var.region}"
  node_tag    = "${local.prefix}-gke-node"

  labels = merge(var.labels, {
    environment = var.environment
    managed-by  = "terraform"
  })
}

module "vpc" {
  source = "../../modules/vpc"

  project_id  = var.project_id
  name        = "${local.prefix}-vpc"
  description = "${var.environment} VPC for GKE"

  firewall_rules = {
    allow-iap-ssh = {
      description = "SSH to GKE nodes through Identity-Aware Proxy only"
      ranges      = ["35.235.240.0/20"]
      target_tags = [local.node_tag]
      allow       = [{ protocol = "tcp", ports = ["22"] }]
    }
  }
}

module "subnets" {
  source = "../../modules/subnets"

  project_id = var.project_id
  network    = module.vpc.self_link

  subnets = {
    (local.subnet_name) = {
      region      = var.region
      cidr        = var.network_cidrs.nodes
      description = "${var.environment} GKE nodes"
      secondary_ranges = {
        pods     = var.network_cidrs.pods
        services = var.network_cidrs.services
      }
      flow_logs = var.enable_flow_logs
    }
  }
}

module "cloud_nat" {
  source = "../../modules/cloud-nat"

  project_id   = var.project_id
  name         = "${local.prefix}-nat"
  region       = var.region
  network      = module.vpc.self_link
  nat_ip_count = var.nat_ip_count
}

module "gke" {
  source = "../../modules/gke"

  project_id  = var.project_id
  name        = "${local.prefix}-gke"
  description = "${var.environment} private GKE Standard cluster"
  location    = var.gke_location

  network             = module.vpc.self_link
  subnetwork          = module.subnets.self_links[local.subnet_name]
  pods_range_name     = "pods"
  services_range_name = "services"

  master_ipv4_cidr_block     = var.network_cidrs.master
  enable_private_endpoint    = var.gke_enable_private_endpoint
  master_authorized_networks = var.gke_master_authorized_networks

  release_channel     = var.gke_release_channel
  deletion_protection = var.gke_deletion_protection
  node_pools          = var.gke_node_pools
  node_tags           = [local.node_tag]
  labels              = local.labels

  # Private nodes need NAT for egress (image pulls from non-Google registries, etc).
  depends_on = [module.cloud_nat]
}
