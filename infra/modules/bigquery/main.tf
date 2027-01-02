# Dataset and table for scored events. Pub/Sub writes rows straight
# into the table. The columns match what the scorer publishes.
# The raw prompt text is NOT stored.

resource "google_bigquery_dataset" "radar" {
  project    = var.project_id
  dataset_id = var.dataset_id
  location   = var.location

  # Lets "destroy" remove the dataset even if it has tables with rows.
  delete_contents_on_destroy = true
}

resource "google_bigquery_table" "scored_events" {
  project    = var.project_id
  dataset_id = google_bigquery_dataset.radar.dataset_id
  table_id   = var.table_id

  # Same idea as the cluster: this is throwaway demo data.
  deletion_protection = false

  schema = jsonencode([
    { name = "id", type = "STRING", mode = "REQUIRED" },
    { name = "ts", type = "FLOAT", mode = "REQUIRED", description = "Event time, seconds since 1970" },
    { name = "user_id", type = "STRING", mode = "REQUIRED" },
    { name = "event_type", type = "STRING", mode = "REQUIRED" },
    { name = "domain", type = "STRING", mode = "REQUIRED" },
    { name = "tool_status", type = "STRING", mode = "NULLABLE" },
    { name = "score", type = "INTEGER", mode = "REQUIRED" },
    { name = "label", type = "STRING", mode = "REQUIRED" },
  ])
}
