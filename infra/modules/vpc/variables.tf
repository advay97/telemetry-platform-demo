variable "project_id" {
  type        = string
  description = "The Google Cloud project ID to create the network in."
}

variable "region" {
  type        = string
  description = "The region for the subnet."
  default     = "us-central1"
}

variable "network_name" {
  type        = string
  description = "The name of the VPC."
}

variable "subnet_cidr" {
  type        = string
  description = "The primary IP range for the subnet, in CIDR notation."
}

variable "pods_cidr" {
  type        = string
  description = "The secondary IP range for GKE pods, in CIDR notation."
}

variable "services_cidr" {
  type        = string
  description = "The secondary IP range for GKE services, in CIDR notation."
}
