output "state_bucket" {
  description = "Terraform state bucket name (must match envs/*/backend.tf)."
  value       = google_storage_bucket.tfstate.name
}

output "wif_provider" {
  description = "Set as GitHub repository variable GCP_WIF_PROVIDER."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "plan_service_account" {
  description = "Set as GitHub repository variable GCP_PLAN_SA."
  value       = google_service_account.plan.email
}

output "apply_service_account" {
  description = "Set as GitHub repository variable GCP_APPLY_SA."
  value       = google_service_account.apply.email
}
