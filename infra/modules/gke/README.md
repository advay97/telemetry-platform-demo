# Module: gke

A Standard zonal GKE cluster with Workload Identity turned on, and one node pool running as a dedicated service account.

## What it creates

- `google_container_cluster.cluster`: zonal cluster, Regular release channel, uses the secondary ranges from the `vpc` module, Workload Identity pool `<project>.svc.id.goog`, `deletion_protection = false` so `destroy` works.
- `google_container_node_pool.nodes`: the node pool (default 3 nodes of `e2-standard-2`, 30 GB disks), using `GKE_METADATA` so pods can use Workload Identity.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project for the cluster. |
| `zone` | `string` | `us-central1-a` | Single zone, which makes it a zonal cluster. |
| `cluster_name` | `string` | none | Cluster name. |
| `network_id / subnet_id` | `string` | none | From the `vpc` module. |
| `pods_range_name / services_range_name` | `string` | none | Secondary range names from the `vpc` module. |
| `node_service_account` | `string` | none | Email of the node account from the `iam` module. |
| `machine_type` | `string` | `e2-standard-2` | Node size. Check the price before applying. |
| `node_count` | `number` | `3` | Nodes in the pool. A starting guess, not measured. |
| `disk_size_gb` | `number` | `30` | Boot disk per node. |

## Outputs

| Name | What it is |
|---|---|
| `cluster_name` | Cluster name. |
| `cluster_location` | Zone of the cluster. |
| `workload_pool` | Workload Identity pool, used by `workload-identity`. |

## Notes

- `remove_default_node_pool` with `initial_node_count` gives a deprecation warning on the current provider (8.12.0). The provider suggests omitting `initial_node_count` on cluster versions 1.36.4 and newer. The current form plans fine. If apply complains, switch to the newer form.
- Nodes have public addresses, so no Cloud NAT is needed. Access to the API server still needs Google credentials.
- Machine type and node count have not been checked against the free credit or real memory use yet.

## Used by

`infra/live/dev/gke`. Depends on `vpc` and `iam`.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
