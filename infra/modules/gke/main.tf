# Standard zonal GKE cluster with Workload Identity turned on.
# Nodes are public (no Cloud NAT needed). Access to the API server is
# still controlled by Google credentials.

resource "google_container_cluster" "cluster" {
  project  = var.project_id
  name     = var.cluster_name
  location = var.zone

  network    = var.network_id
  subnetwork = var.subnet_id

  # We want our own node pool (below) so we can control its size and
  # service account. GKE makes us create a first pool, so we ask for
  # one node and then remove it right after the cluster is created.
  remove_default_node_pool = true
  initial_node_count       = 1

  # The provider default is true, which makes "destroy" fail.
  # This is a throwaway demo cluster, so we turn it off.
  deletion_protection = false

  release_channel {
    channel = "REGULAR"
  }

  # Use the secondary ranges from the VPC module for pods and services.
  ip_allocation_policy {
    cluster_secondary_range_name  = var.pods_range_name
    services_secondary_range_name = var.services_range_name
  }

  # Workload Identity: pods can act as a Google service account
  # without any key file.
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

resource "google_container_node_pool" "nodes" {
  project    = var.project_id
  name       = "${var.cluster_name}-pool"
  location   = var.zone
  cluster    = google_container_cluster.cluster.name
  node_count = var.node_count

  node_config {
    machine_type = var.machine_type
    disk_size_gb = var.disk_size_gb
    disk_type    = "pd-balanced"

    # Nodes run as our own least-privilege service account, not the
    # default Compute Engine one.
    service_account = var.node_service_account
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    # Needed for Workload Identity: pods talk to the GKE metadata
    # server instead of the node's own identity.
    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}
