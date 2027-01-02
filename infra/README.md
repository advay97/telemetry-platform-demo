# infra: Terraform modules and Terragrunt units

Infrastructure for the cloud run (Phase 6). Modules say what a piece of
infrastructure is. Units (in `live/`) say where it goes and with what values.

```
infra/
  modules/            one folder per piece, each with its own README
    vpc/              network, subnet and the address ranges GKE needs
    iam/              service accounts (nodes, generator, scorer)
    gke/              Standard zonal cluster and one node pool
    workload-identity/ lets pods act as a Google service account, no keys
    bucket/           private bucket holding the three list files
    bigquery/         dataset and table for scored events
    pubsub/           topic and a subscription that writes into BigQuery
  live/
    root.hcl          shared settings: remote state, provider
    dev/              one unit per module (vpc, iam, gke, workload-identity, bucket, bigquery, pubsub)
    prod/             empty for now (vpc folder only), nothing here has been applied
```

## How the units depend on each other

| Unit | Needs first |
|---|---|
| `vpc` | nothing |
| `iam` | nothing |
| `bigquery` | nothing |
| `gke` | `vpc`, `iam` |
| `workload-identity` | `gke`, `iam` |
| `bucket` | `iam` |
| `pubsub` | `bigquery`, `iam` |

Terragrunt builds them in this order and destroys them in the reverse order. For `plan` and `validate` only, each
dependency has fake "mock" outputs, so we can preview everything before any
of it exists.

## What you need before running anything

Everything runs inside the dev container, not in the Windows shell.

1. Google Cloud login: `gcloud auth login` and `gcloud auth application-default login`.
2. Two environment variables in the same terminal. They are never committed:
   - `GCP_PROJECT_ID`: the project to build in.
   - `TF_STATE_BUCKET`: the bucket that stores Terraform state.
3. The state bucket itself. It is created by hand, not by Terraform, so that
   `destroy` never deletes its own memory. See `docs/REBUILD.md`.
4. A billing alert on the project, before anything is created.

## Commands

From `infra/live/dev`:

```
terragrunt run --all plan      # read-only, safe: shows what would be created
terragrunt run --all apply     # builds everything (costs trial credit)
terragrunt run --all destroy   # removes everything in reverse order
```

Status on 2027-01-01: `plan` ran for all 7 units (26 resources to add).
`apply` and `destroy` were run for the `vpc` unit only (a rehearsal). The
`--all` forms of `apply` and `destroy` have not been run yet.

## Rules

- No account IDs, hostnames, tokens or credentials in this folder. Values come
  from environment variables.
- One cloud run at a time: apply, check, capture proof, destroy, all in one
  sitting. A rebuild the next morning is fine and counts as proof that it is repeatable.
- After a destroy, check that nothing is left: `gcloud container clusters list`,
  `gcloud compute instances list`, `gcloud compute networks list`. Delete the
  state bucket by hand at the very end.

## Known loose ends

- `prod/` has no configuration yet.
- Each module folder and each unit folder has its own `.terraform.lock.hcl`.
  Only the unit ones matter. Tidy later.
- The `gke` module shows a provider deprecation warning (see its README).
- Evidence for all of this is in `docs/PHASE6_PROOF.md`.
