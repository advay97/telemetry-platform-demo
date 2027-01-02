variable "project_id" {
  description = "GCP project that will hold the service accounts."
  type        = string
}

variable "name_prefix" {
  description = "Prefix for service account IDs, so they are easy to recognise."
  type        = string
  default     = "radar"
}
