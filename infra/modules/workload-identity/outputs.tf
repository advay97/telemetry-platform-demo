output "members" {
  description = "The Kubernetes identities that were granted access, by label."
  value       = { for k, b in google_service_account_iam_member.binding : k => b.member }
}
