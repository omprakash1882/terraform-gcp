variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "name" {
  description = "Cluster name."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,38}[a-z0-9])?$", var.name))
    error_message = "name must be lowercase letters, digits and hyphens, max 40 chars."
  }
}

variable "description" {
  description = "Cluster description."
  type        = string
  default     = "Managed by Terraform"
}

variable "location" {
  description = "A region (regional cluster, HA control plane) or a zone (zonal cluster, cheaper)."
  type        = string
}

variable "node_locations" {
  description = "Zones for nodes. Empty uses GKE defaults (all zones for regional clusters)."
  type        = list(string)
  default     = []
}

variable "network" {
  description = "Self link of the VPC network."
  type        = string
}

variable "subnetwork" {
  description = "Self link of the node subnet."
  type        = string
}

variable "pods_range_name" {
  description = "Name of the subnet secondary range used for Pod IPs."
  type        = string
}

variable "services_range_name" {
  description = "Name of the subnet secondary range used for Service IPs."
  type        = string
}

variable "master_ipv4_cidr_block" {
  description = "/28 range for the control plane. Must not overlap any range in the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.master_ipv4_cidr_block, 0)) && endswith(var.master_ipv4_cidr_block, "/28")
    error_message = "master_ipv4_cidr_block must be a valid /28 CIDR."
  }
}

variable "enable_private_endpoint" {
  description = "Disable the public IP endpoint of the control plane entirely."
  type        = bool
  default     = true
}

variable "enable_dns_endpoint" {
  description = "Allow IAM-authenticated access to the control plane through its DNS endpoint."
  type        = bool
  default     = true
}

variable "master_authorized_networks" {
  description = "CIDRs allowed to reach the control plane IP endpoint(s)."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "release_channel" {
  description = "GKE release channel: RAPID, REGULAR or STABLE."
  type        = string
  default     = "REGULAR"

  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "release_channel must be RAPID, REGULAR or STABLE."
  }
}

variable "deletion_protection" {
  description = "Prevent Terraform from destroying the cluster."
  type        = bool
  default     = true
}

variable "maintenance_window" {
  description = "Recurring maintenance window (RFC 5545 recurrence, UTC times)."
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
  default = {
    start_time = "2026-01-03T02:00:00Z"
    end_time   = "2026-01-03T08:00:00Z"
    recurrence = "FREQ=WEEKLY;BYDAY=SA,SU"
  }
}

variable "node_pools" {
  description = "Node pools keyed by name. min/max counts are per zone."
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

  validation {
    condition     = alltrue([for p in values(var.node_pools) : p.min_count <= p.max_count])
    error_message = "Each node pool min_count must be <= max_count."
  }
}

variable "node_tags" {
  description = "Network tags applied to all nodes (used by firewall rules)."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels applied to the cluster and nodes."
  type        = map(string)
  default     = {}
}
