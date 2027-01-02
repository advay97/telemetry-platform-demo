include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/pubsub"
}

dependency "bigquery" {
  config_path = "../bigquery"

  mock_outputs = {
    dataset_id = "radar"
    table_ref  = "mock-project.radar.scored_events"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    scorer_email = "mock-scorer@example.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id = get_env("GCP_PROJECT_ID")
  dataset_id = dependency.bigquery.outputs.dataset_id
  table_ref  = dependency.bigquery.outputs.table_ref

  # Only the scorer may publish.
  publishers = {
    scorer = dependency.iam.outputs.scorer_email
  }
}
