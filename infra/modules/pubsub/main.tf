# Topic for scored events, plus a subscription that writes every message
# into a BigQuery table (no code of ours sits in between).

data "google_project" "this" {
  project_id = var.project_id
}

locals {
  # The Google-managed account that Pub/Sub uses when it writes to BigQuery.
  pubsub_agent = "serviceAccount:service-${data.google_project.this.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

resource "google_pubsub_topic" "events" {
  project = var.project_id
  name    = var.topic_name
}

# Pub/Sub needs to be allowed to write rows into our dataset.
resource "google_bigquery_dataset_iam_member" "pubsub_writes" {
  for_each = toset(["roles/bigquery.dataEditor", "roles/bigquery.metadataViewer"])

  project    = var.project_id
  dataset_id = var.dataset_id
  role       = each.value
  member     = local.pubsub_agent
}

resource "google_pubsub_subscription" "to_bigquery" {
  project = var.project_id
  name    = var.subscription_name
  topic   = google_pubsub_topic.events.id

  bigquery_config {
    table = var.table_ref
    # Read column names and types from the table. Each message is a
    # JSON object whose fields match the columns.
    use_table_schema = true
    # Ignore JSON fields that have no column, instead of failing.
    drop_unknown_fields = true
  }

  # The permission above must exist before the subscription is created.
  depends_on = [google_bigquery_dataset_iam_member.pubsub_writes]
}

# Only the listed service accounts may publish, and only to this topic.
resource "google_pubsub_topic_iam_member" "publisher" {
  for_each = var.publishers

  project = var.project_id
  topic   = google_pubsub_topic.events.name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${each.value}"
}
