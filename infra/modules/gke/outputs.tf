output "cluster_name" {
  description = "Name of the cluster."
  value       = google_container_cluster.cluster.name
}

output "cluster_location" {
  description = "Zone the cluster runs in."
  value       = google_container_cluster.cluster.location
}

output "workload_pool" {
  description = "Workload Identity pool, used when binding service accounts."
  value       = "${var.project_id}.svc.id.goog"
}
