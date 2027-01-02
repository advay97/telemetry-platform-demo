# Module: iam

The Google service accounts the project needs, and the roles for the one that runs the nodes. Permissions for the app accounts are granted on the single resource each one needs, inside the `bucket` and `pubsub` modules, not here.

## What it creates

- `google_service_account.nodes`: what the GKE machines run as.
- `google_project_iam_member.nodes`: four roles for it (log writer, metric writer, monitoring viewer, resource metadata writer). Nothing else.
- `google_service_account.generator`: identity for the generator pods.
- `google_service_account.scorer`: identity for the scorer pods.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project that holds the accounts. |
| `name_prefix` | `string` | `radar` | Prefix for the account IDs, for example `radar-scorer`. |

## Outputs

| Name | What it is |
|---|---|
| `nodes_email` | Email of the node account (goes to `gke`). |
| `generator_email / scorer_email` | Emails of the app accounts (go to `bucket` and `pubsub`). |
| `generator_name / scorer_name` | Full resource names (go to `workload-identity`). |

## Notes

- No keys are created. Pods reach these accounts through Workload Identity.
- Plan on 2027-01-01: 7 to add (3 accounts, 4 roles).

## Used by

`infra/live/dev/iam`. Used by `gke`, `workload-identity`, `bucket` and `pubsub`.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
