include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/workload-identity"
}

# Depends on gke because the identity pool only exists once the cluster does.
dependency "gke" {
  config_path = "../gke"

  mock_outputs = {
    workload_pool = "mock-project.svc.id.goog"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    generator_name = "projects/mock/serviceAccounts/mock-generator@mock.iam.gserviceaccount.com"
    scorer_name    = "projects/mock/serviceAccounts/mock-scorer@mock.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  workload_pool = dependency.gke.outputs.workload_pool
  namespace     = "radar"

  bindings = {
    generator = {
      service_account_name = dependency.iam.outputs.generator_name
      ksa_name             = "radar-generator"
    }
    scorer = {
      service_account_name = dependency.iam.outputs.scorer_name
      ksa_name             = "radar-scorer"
    }
  }
}
