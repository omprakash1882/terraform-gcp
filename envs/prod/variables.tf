variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "environment" {
  description = "Environment name, used as the prefix for every resource."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "region" {
  description = "Region for the subnet, Cloud NAT and provider default."
  type        = string
}

variable "labels" {
  description = "Extra labels applied to resources that support them."
  type        = map(string)
  default     = {}
}

# ----------------------------- Network -----------------------------
variable "network_cidrs" {
  description = "CIDR plan for this environment. Keep ranges unique across envs so VPCs can be peered later."
  type = object({
    nodes    = string
    pods     = string
    services = string
    master   = string
  })
}

variable "nat_ip_count" {
  description = "Static NAT egress IPs. 0 = auto-allocated."
  type        = number
  default     = 0
}

variable "enable_flow_logs" {
  description = "Enable VPC flow logs on the GKE subnet."
  type        = bool
  default     = false
}

# ------------------------------- GKE -------------------------------
variable "gke_location" {
  description = "Zone (zonal cluster) or region (regional cluster)."
  type        = string
}

variable "gke_release_channel" {
  description = "GKE release channel."
  type        = string
  default     = "REGULAR"
}

variable "gke_deletion_protection" {
  description = "Prevent the cluster from being destroyed by Terraform."
  type        = bool
  default     = true
}

variable "gke_enable_private_endpoint" {
  description = "Disable the public IP control-plane endpoint."
  type        = bool
  default     = true
}

variable "gke_master_authorized_networks" {
  description = "CIDRs allowed to reach the control-plane IP endpoint."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "gke_node_pools" {
  description = "Node pools. See modules/gke for all options."
  type = map(object({
    machine_type   = optional(string, "e2-standard-4")
    min_count      = optional(number, 1)
    max_count      = optional(number, 3)
    disk_size_gb   = optional(number, 100)
    disk_type      = optional(string, "pd-balanced")
    image_type     = optional(string, "COS_CONTAINERD")
    spot           = optional(bool, false)
    node_locations = optional(list(string), [])
    labels         = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })), [])
  }))
}
