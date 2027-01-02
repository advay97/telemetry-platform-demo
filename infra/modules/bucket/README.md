# Module: bucket

A private Cloud Storage bucket that holds the three list files, read-only for the app accounts.

## What it creates

- `google_storage_bucket.lists`: uniform access, public access blocked, `force_destroy = true` so `destroy` removes it with its files.
- `google_storage_bucket_object.lists`: uploads every file in `lists_dir`.
- `google_storage_bucket_iam_member.reader`: `roles/storage.objectViewer` on this bucket only, for each account in `readers`.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project for the bucket. |
| `bucket_name` | `string` | none | Globally unique name. |
| `location` | `string` | `us-central1` | Bucket region. |
| `lists_dir` | `string` | none | Folder whose files are uploaded. |
| `readers` | `map(string)` | `{}` | Label to service account email. Labels must be known at plan time. |

## Outputs

| Name | What it is |
|---|---|
| `bucket_name` | Bucket name. |
| `bucket_url` | `gs://` URL. |

## Notes

- The files are copies of `charts/radar/files/`, which is where the unit points `lists_dir`.
- Whether `us-central1` is inside the Cloud Storage free tier was not re-checked (see `docs/FREE_TIER.md`).
- Plan on 2027-01-01: 6 to add (bucket, 3 files, 2 reader grants).

## Used by

`infra/live/dev/bucket`. Depends on `iam`.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
