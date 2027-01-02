include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/bucket"
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    generator_email = "mock-generator@example.iam.gserviceaccount.com"
    scorer_email    = "mock-scorer@example.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id  = get_env("GCP_PROJECT_ID")
  bucket_name = "radar-lists-${get_env("GCP_PROJECT_ID")}"
  location    = "us-central1"

  # The list files already live in the Helm chart. get_parent_terragrunt_dir()
  # is the folder holding root.hcl (infra/live), so go up two levels.
  lists_dir = "${get_parent_terragrunt_dir()}/../../charts/radar/files"

  readers = {
    generator = dependency.iam.outputs.generator_email
    scorer    = dependency.iam.outputs.scorer_email
  }
}
