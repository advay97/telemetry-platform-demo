variable "project_id" {
  description = "GCP project that will hold the cluster."
  type        = string
}

variable "zone" {
  description = "Zone for the cluster. A single zone makes it a zonal cluster, which is what the free credit covers."
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
}

variable "network_id" {
  description = "ID of the VPC network, from the vpc module output."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet, from the vpc module output."
  type        = string
}

variable "pods_range_name" {
  description = "Name of the subnet secondary range used for pod IPs."
  type        = string
}

variable "services_range_name" {
  description = "Name of the subnet secondary range used for service IPs."
  type        = string
}

variable "node_service_account" {
  description = "Email of the service account the nodes run as (from the iam module)."
  type        = string
}

variable "machine_type" {
  description = "VM size for each node. Check the price before applying."
  type        = string
  default     = "e2-standard-2"
}

variable "node_count" {
  description = "Number of nodes in the one node pool."
  type        = number
  default     = 3
}

variable "disk_size_gb" {
  description = "Boot disk size per node in GB. Kept small to save cost."
  type        = number
  default     = 30
}
