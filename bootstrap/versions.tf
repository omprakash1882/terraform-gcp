terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }

  # Step 1: apply with local state.
  # Step 2: uncomment, then run `terraform init -migrate-state` to move this state into the bucket.
  # backend "gcs" {
  #   bucket = "project-b7ee0284-a32d-48c6-8bc-tfstate"
  #   prefix = "bootstrap"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
