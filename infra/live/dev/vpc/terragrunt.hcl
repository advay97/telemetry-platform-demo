# The dev network. The code lives in infra/modules/vpc, this file only supplies the values.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/vpc"
}

inputs = {
  project_id    = get_env("GCP_PROJECT_ID")
  region        = "us-central1"
  network_name  = "radar-dev"
  subnet_cidr   = "10.10.0.0/20"
  pods_cidr     = "10.20.0.0/16"
  services_cidr = "10.30.0.0/20"
}
