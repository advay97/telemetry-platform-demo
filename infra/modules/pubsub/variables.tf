variable "project_id" {
  description = "GCP project that will hold the topic."
  type        = string
}

variable "topic_name" {
  description = "Name of the topic the scorer publishes to."
  type        = string
  default     = "radar-scored-events"
}

variable "subscription_name" {
  description = "Name of the subscription that writes into BigQuery."
  type        = string
  default     = "radar-scored-events-to-bq"
}

variable "dataset_id" {
  description = "BigQuery dataset the subscription writes to."
  type        = string
}

variable "table_ref" {
  description = "BigQuery table as project.dataset.table."
  type        = string
}

variable "publishers" {
  description = "Map of label => service account email that may publish. Labels must be known at plan time."
  type        = map(string)
  default     = {}
}
