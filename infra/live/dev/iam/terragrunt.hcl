include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/iam"
}

inputs = {
  project_id  = get_env("GCP_PROJECT_ID")
  name_prefix = "radar"
}
