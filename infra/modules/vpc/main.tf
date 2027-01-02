# The two secondary range names are typed once here, so the subnet and the outputs always agree.
locals {
  pods_range_name     = "pods"
  services_range_name = "services"
}

# The network itself. It has no IP range of its own, the subnet below holds those.
resource "google_compute_network" "vpc" {
  project = var.project_id
  name    = var.network_name

  # Without this, Google creates a subnet in every region. We want only ours.
  auto_create_subnetworks = false
}

# One subnet in one region. GKE nodes, pods and services each get their own range.
resource "google_compute_subnetwork" "subnet" {
  project = var.project_id
  name    = "${var.network_name}-subnet"
  region  = var.region
  network = google_compute_network.vpc.id

  # Nodes take their IPs from this range.
  ip_cidr_range = var.subnet_cidr

  # Lets machines without a public IP reach Google APIs such as Pub/Sub and BigQuery.
  private_ip_google_access = true

  # The GKE module will refer to these two ranges by name.
  secondary_ip_range {
    range_name    = local.pods_range_name
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = local.services_range_name
    ip_cidr_range = var.services_cidr
  }
}
