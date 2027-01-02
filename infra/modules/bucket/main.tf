# Private bucket that holds the three list files.
# Pods read it through Workload Identity, with read-only access.

resource "google_storage_bucket" "lists" {
  project  = var.project_id
  name     = var.bucket_name
  location = var.location

  storage_class = "STANDARD"

  # Only IAM decides who can read. No per-file ACLs.
  uniform_bucket_level_access = true
  # Nobody can make this bucket public by mistake.
  public_access_prevention = "enforced"

  # Lets "destroy" delete the bucket even though it has files in it.
  # Fine here: the files are copies of what is in Git.
  force_destroy = true
}

# Upload every file in the lists folder. Terraform re-uploads a file
# if its content changes.
resource "google_storage_bucket_object" "lists" {
  for_each = fileset(var.lists_dir, "*")

  bucket = google_storage_bucket.lists.name
  name   = each.value
  source = "${var.lists_dir}/${each.value}"
}

# Read-only access, on this bucket only.
resource "google_storage_bucket_iam_member" "reader" {
  for_each = var.readers

  bucket = google_storage_bucket.lists.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${each.value}"
}
