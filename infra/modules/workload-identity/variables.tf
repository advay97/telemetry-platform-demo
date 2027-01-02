variable "workload_pool" {
  description = "Workload Identity pool of the cluster, from the gke module output."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace the app runs in."
  type        = string
  default     = "radar"
}

variable "bindings" {
  description = "Map of label => which Google service account a Kubernetes service account may act as."
  type = map(object({
    service_account_name = string
    ksa_name             = string
  }))
}
