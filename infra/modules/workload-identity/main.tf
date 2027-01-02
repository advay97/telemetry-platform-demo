# Lets one Kubernetes service account (inside the cluster) act as one
# Google service account. No key files are involved.
# This is a separate module because the pool named in "member" only
# exists once the cluster has been created.

resource "google_service_account_iam_member" "binding" {
  for_each = var.bindings

  service_account_id = each.value.service_account_name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.workload_pool}[${var.namespace}/${each.value.ksa_name}]"
}
