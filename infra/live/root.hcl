# Shared settings for every unit under infra/live.
# Anything that identifies the account (project ID, state bucket name) comes from
# environment variables, so none of it is stored in Git.

# Where Terraform keeps its state: the bucket we created by hand.
# The prefix is the unit's folder path, so each unit gets its own state file.
remote_state {
  backend = "gcs"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket               = get_env("TF_STATE_BUCKET")
    prefix               = path_relative_to_include()
    skip_bucket_creation = true
  }
}

# The Google provider settings, written into every unit so the modules stay free of them.
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "google" {
  project = "${get_env("GCP_PROJECT_ID")}"
  region  = "us-central1"
}
EOF
}
