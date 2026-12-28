terraform {
  backend "gcs" {
    bucket = "project-b7ee0284-a32d-48c6-8bc-tfstate"
    prefix = "envs/staging"
  }
}
