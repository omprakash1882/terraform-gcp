variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "name" {
  description = "Name of the Cloud NAT. The router is named <name>-router."
  type        = string
}

variable "region" {
  description = "Region for the Cloud Router and NAT. Must match the region of the subnets being NATed."
  type        = string
}

variable "network" {
  description = "Self link of the VPC network."
  type        = string
}

variable "subnetworks" {
  description = "Subnet self links to NAT. Empty list NATs every subnet in the region."
  type        = list(string)
  default     = []
}

variable "router_asn" {
  description = "Private ASN for the Cloud Router."
  type        = number
  default     = 64514
}

variable "nat_ip_count" {
  description = "Number of static external IPs to reserve for NAT. 0 = auto-allocated IPs."
  type        = number
  default     = 0

  validation {
    condition     = var.nat_ip_count >= 0
    error_message = "nat_ip_count must be 0 or greater."
  }
}

variable "enable_dynamic_port_allocation" {
  description = "Scale NAT ports per VM between min and max automatically. Recommended for GKE."
  type        = bool
  default     = true
}

variable "min_ports_per_vm" {
  description = "Minimum NAT ports allocated per VM."
  type        = number
  default     = 64
}

variable "max_ports_per_vm" {
  description = "Maximum NAT ports per VM when dynamic port allocation is on."
  type        = number
  default     = 4096
}

variable "log_filter" {
  description = "NAT logging filter: ERRORS_ONLY, TRANSLATIONS_ONLY or ALL."
  type        = string
  default     = "ERRORS_ONLY"

  validation {
    condition     = contains(["ERRORS_ONLY", "TRANSLATIONS_ONLY", "ALL"], var.log_filter)
    error_message = "log_filter must be ERRORS_ONLY, TRANSLATIONS_ONLY or ALL."
  }
}
