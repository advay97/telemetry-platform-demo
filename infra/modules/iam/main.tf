# Three service accounts, each with its own small job:
#   nodes     - what the GKE VMs run as (write logs and metrics only)
#   generator - what the generator pods act as (will read the lists bucket)
#   scorer    - what the scorer pods act as (read the lists bucket, publish to Pub/Sub)
# The bucket and Pub/Sub permissions are granted inside those modules,
# on the single resource each account needs, not on the whole project.

locals {
  # The usual minimum for GKE nodes: send logs and metrics, nothing else.
  node_roles = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/stackdriver.resourceMetadata.writer",
  ])
}

resource "google_service_account" "nodes" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-gke-nodes"
  display_name = "GKE nodes"
}

resource "google_project_iam_member" "nodes" {
  for_each = local.node_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.nodes.email}"
}

resource "google_service_account" "generator" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-generator"
  display_name = "Radar generator pods"
}

resource "google_service_account" "scorer" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-scorer"
  display_name = "Radar scorer pods"
}
