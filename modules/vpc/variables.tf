variable "project_id" {
  description = "GCP project ID the VPC is created in."
  type        = string
}

variable "name" {
  description = "Name of the VPC network."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.name))
    error_message = "name must be lowercase letters, digits and hyphens, start with a letter, max 63 chars."
  }
}

variable "description" {
  description = "Description of the VPC network."
  type        = string
  default     = "Managed by Terraform"
}

variable "routing_mode" {
  description = "Dynamic routing mode: GLOBAL or REGIONAL."
  type        = string
  default     = "GLOBAL"

  validation {
    condition     = contains(["GLOBAL", "REGIONAL"], var.routing_mode)
    error_message = "routing_mode must be GLOBAL or REGIONAL."
  }
}

variable "mtu" {
  description = "MTU of the network. 1460 is the GCP default, 8896 enables jumbo frames."
  type        = number
  default     = 1460

  validation {
    condition     = var.mtu >= 1300 && var.mtu <= 8896
    error_message = "mtu must be between 1300 and 8896."
  }
}

variable "delete_default_routes_on_create" {
  description = "Delete the default 0.0.0.0/0 internet route when the network is created."
  type        = bool
  default     = false
}

variable "firewall_rules" {
  description = "Firewall rules keyed by short name. The VPC name is prefixed to each rule name."
  type = map(object({
    description    = optional(string, "Managed by Terraform")
    direction      = optional(string, "INGRESS")
    priority       = optional(number, 1000)
    ranges         = list(string)
    target_tags    = optional(list(string), [])
    enable_logging = optional(bool, false)
    allow = optional(list(object({
      protocol = string
      ports    = optional(list(string))
    })), [])
    deny = optional(list(object({
      protocol = string
      ports    = optional(list(string))
    })), [])
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.firewall_rules) : contains(["INGRESS", "EGRESS"], r.direction)])
    error_message = "Each firewall rule direction must be INGRESS or EGRESS."
  }

  validation {
    condition     = alltrue([for r in values(var.firewall_rules) : (length(r.allow) > 0) != (length(r.deny) > 0)])
    error_message = "Each firewall rule must set exactly one of allow or deny."
  }
}
