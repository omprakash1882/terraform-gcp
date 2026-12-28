variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "Default region for the provider."
  type        = string
  default     = "us-central1"
}

variable "state_bucket_name" {
  description = "Name of the Terraform state bucket. Defaults to <project_id>-tfstate."
  type        = string
  default     = null
}

variable "state_bucket_location" {
  description = "Location of the state bucket."
  type        = string
  default     = "US"
}

variable "github_repository" {
  description = "GitHub repository allowed to authenticate, in owner/name form."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "github_repository must be in owner/name form."
  }
}

variable "wif_pool_id" {
  description = "Workload Identity Pool ID. Deleted pools are soft-deleted for 30 days, so pick a new ID if you recreate it."
  type        = string
  default     = "github"
}
