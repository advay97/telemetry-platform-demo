variable "project_id" {
  description = "GCP project that will hold the bucket."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "location" {
  description = "Bucket location. Use a single region that the Cloud Storage free tier covers."
  type        = string
  default     = "us-central1"
}

variable "lists_dir" {
  description = "Folder on disk whose files are uploaded to the bucket (the three list files)."
  type        = string
}

variable "readers" {
  description = "Map of label => service account email that may read the files. Labels must be known at plan time."
  type        = map(string)
  default     = {}
}
