include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/gke"
}

# "dependency" does two things: it makes Terragrunt build the vpc and iam
# units first (and destroy them last), and it lets us read their outputs.
# mock_outputs are fake values used ONLY for validate and plan when the
# real unit has not been applied yet.
dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    network_id          = "mock-network-id"
    subnet_id           = "mock-subnet-id"
    pods_range_name     = "pods"
    services_range_name = "services"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    nodes_email = "mock-nodes@example.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id           = get_env("GCP_PROJECT_ID")
  zone                 = "us-central1-a"
  cluster_name         = "radar-dev"
  network_id           = dependency.vpc.outputs.network_id
  subnet_id            = dependency.vpc.outputs.subnet_id
  pods_range_name      = dependency.vpc.outputs.pods_range_name
  services_range_name  = dependency.vpc.outputs.services_range_name
  node_service_account = dependency.iam.outputs.nodes_email
  machine_type         = "e2-standard-2"
  node_count           = 3
}
