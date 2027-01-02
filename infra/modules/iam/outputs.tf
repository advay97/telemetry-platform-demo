output "nodes_email" {
  description = "Email of the node service account (goes to the gke module)."
  value       = google_service_account.nodes.email
}

output "generator_email" {
  description = "Email of the generator service account."
  value       = google_service_account.generator.email
}

output "scorer_email" {
  description = "Email of the scorer service account."
  value       = google_service_account.scorer.email
}

output "generator_name" {
  description = "Full resource name of the generator service account (used for bindings)."
  value       = google_service_account.generator.name
}

output "scorer_name" {
  description = "Full resource name of the scorer service account (used for bindings)."
  value       = google_service_account.scorer.name
}
