# Module: pubsub

A topic for scored events and a subscription that writes each message straight into the BigQuery table.

## What it creates

- `google_pubsub_topic.events`: the topic.
- `google_pubsub_subscription.to_bigquery`: a BigQuery subscription using the table's schema. Each message must be a JSON object whose fields match the columns. Unknown fields are dropped.
- `google_bigquery_dataset_iam_member.pubsub_writes`: lets Google's own Pub/Sub account write to the dataset (data editor and metadata viewer).
- `google_pubsub_topic_iam_member.publisher`: `roles/pubsub.publisher` on this topic only, for each account in `publishers`.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project for the topic. |
| `topic_name` | `string` | `radar-scored-events` | Topic name. |
| `subscription_name` | `string` | `radar-scored-events-to-bq` | Subscription name. |
| `dataset_id` | `string` | none | Dataset the subscription writes to. |
| `table_ref` | `string` | none | `project.dataset.table`. |
| `publishers` | `map(string)` | `{}` | Label to service account email. Labels must be known at plan time. |

## Outputs

| Name | What it is |
|---|---|
| `topic_name` | Topic the scorer publishes to. |
| `subscription_name` | The BigQuery subscription. |

## Notes

- Risk that only apply can show: Google's Pub/Sub account may not exist yet when the grant is made. If apply complains, `gcloud beta services identity create --service=pubsub.googleapis.com` should create it (from memory, check first).
- The app does not publish yet. Until the scorer change is written the topic stays empty.
- Plan on 2027-01-01: 5 to add.

## Used by

`infra/live/dev/pubsub`. Depends on `bigquery` and `iam`.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
