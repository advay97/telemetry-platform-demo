variable "project_id" {
  description = "GCP project that will hold the dataset."
  type        = string
}

variable "dataset_id" {
  description = "Name of the dataset."
  type        = string
  default     = "radar"
}

variable "table_id" {
  description = "Name of the table that holds scored events."
  type        = string
  default     = "scored_events"
}

variable "location" {
  description = "Dataset location."
  type        = string
  default     = "us-central1"
}
