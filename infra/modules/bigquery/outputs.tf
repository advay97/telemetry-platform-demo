output "dataset_id" {
  description = "Dataset name."
  value       = google_bigquery_dataset.radar.dataset_id
}

output "table_ref" {
  description = "Table in the form project.dataset.table (what the Pub/Sub subscription needs)."
  value       = "${var.project_id}.${google_bigquery_dataset.radar.dataset_id}.${google_bigquery_table.scored_events.table_id}"
}
