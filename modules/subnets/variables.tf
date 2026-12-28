variable "project_id" {
  description = "GCP project ID the subnets are created in."
  type        = string
}

variable "network" {
  description = "Self link or ID of the VPC network the subnets belong to."
  type        = string
}

variable "subnets" {
  description = <<-EOT
    Subnets keyed by subnet name.
    secondary_ranges maps a range name to its CIDR (e.g. pods and services ranges for GKE).
  EOT
  type = map(object({
    region                   = string
    cidr                     = string
    description              = optional(string, "Managed by Terraform")
    private_ip_google_access = optional(bool, true)
    secondary_ranges         = optional(map(string), {})
    flow_logs                = optional(bool, false)
    flow_logs_sampling       = optional(number, 0.5)
  }))

  validation {
    condition     = alltrue([for s in values(var.subnets) : can(cidrhost(s.cidr, 0))])
    error_message = "Every subnet cidr must be a valid IPv4 CIDR, e.g. 10.0.0.0/20."
  }

  validation {
    condition = alltrue(flatten([
      for s in values(var.subnets) : [for c in values(s.secondary_ranges) : can(cidrhost(c, 0))]
    ]))
    error_message = "Every secondary range must be a valid IPv4 CIDR."
  }

  validation {
    condition     = alltrue([for k in keys(var.subnets) : can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", k))])
    error_message = "Subnet names (map keys) must be lowercase letters, digits and hyphens. Underscores are not allowed."
  }
}
