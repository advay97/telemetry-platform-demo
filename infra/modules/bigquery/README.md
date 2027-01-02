# Module: bigquery

A dataset and a table that hold scored events. The columns match what the scorer will publish. The raw prompt text is deliberately not stored.

## What it creates

- `google_bigquery_dataset.radar`: `delete_contents_on_destroy = true`.
- `google_bigquery_table.scored_events`: `deletion_protection = false`. Columns: `id`, `ts` (seconds since 1970, FLOAT), `user_id`, `event_type`, `domain`, `tool_status` (nullable), `score` (INTEGER), `label`.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project for the dataset. |
| `dataset_id` | `string` | `radar` | Dataset name. |
| `table_id` | `string` | `scored_events` | Table name. |
| `location` | `string` | `us-central1` | Dataset location. |

## Outputs

| Name | What it is |
|---|---|
| `dataset_id` | Dataset name. |
| `table_ref` | `project.dataset.table`, which the Pub/Sub subscription needs. |

## Notes

- Column names avoid SQL keywords (`user_id` and `event_type`, not `user` and `type`).
- Plan on 2027-01-01: 2 to add.

## Used by

`infra/live/dev/bigquery`. The `pubsub` module writes into it.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
