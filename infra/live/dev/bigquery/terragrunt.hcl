include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/bigquery"
}

inputs = {
  project_id = get_env("GCP_PROJECT_ID")
  dataset_id = "radar"
  table_id   = "scored_events"
  location   = "us-central1"
}
