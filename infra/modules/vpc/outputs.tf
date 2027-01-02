output "network_id" {
  description = "The ID of the VPC."
  value       = google_compute_network.vpc.id
}

output "subnet_id" {
  description = "The ID of the subnet."
  value       = google_compute_subnetwork.subnet.id
}

output "pods_range_name" {
  description = "The name of the secondary range for GKE pods."
  value       = local.pods_range_name
}

output "services_range_name" {
  description = "The name of the secondary range for GKE services."
  value       = local.services_range_name
}
