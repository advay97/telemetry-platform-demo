# Module: workload-identity

Lets a Kubernetes service account act as a Google service account, with no key file. Kept separate from `iam` because the identity pool named in the binding only exists once the cluster has been created.

## What it creates

- `google_service_account_iam_member.binding`: one `roles/iam.workloadIdentityUser` grant for each entry in `bindings`.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `workload_pool` | `string` | none | Pool name from the `gke` module output. |
| `namespace` | `string` | `radar` | Kubernetes namespace of the app. |
| `bindings` | `map(object)` | none | Label to `{ service_account_name, ksa_name }`. Labels must be known at plan time. |

## Outputs

| Name | What it is |
|---|---|
| `members` | The Kubernetes identities that were granted access, by label. |

## Notes

- The two bindings in use are `radar/radar-generator` and `radar/radar-scorer`. The chart does not create these Kubernetes service accounts yet (todo).
- That the pool must exist first is from memory of how Google behaves, not something I verified. The module is built so the order is safe either way.

## Used by

`infra/live/dev/workload-identity`. Depends on `gke` and `iam`.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
