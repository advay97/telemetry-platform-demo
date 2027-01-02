output "bucket_name" {
  description = "Name of the lists bucket."
  value       = google_storage_bucket.lists.name
}

output "bucket_url" {
  description = "gs:// URL of the lists bucket."
  value       = google_storage_bucket.lists.url
}
