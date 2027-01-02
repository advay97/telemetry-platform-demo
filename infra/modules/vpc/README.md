# Module: vpc

A custom network and one subnet, with two extra address ranges that GKE uses for pod and service IPs. This was the first module, written by hand.

## What it creates

- `google_compute_network.vpc`: a VPC with automatic subnets turned off.
- `google_compute_subnetwork.subnet`: one subnet named `<network_name>-subnet`, private Google access on, with secondary ranges named `pods` and `services`.

## Inputs

| Name | Type | Default | What it is |
|---|---|---|---|
| `project_id` | `string` | none | Project that holds the network. |
| `region` | `string` | `us-central1` | Region of the subnet. |
| `network_name` | `string` | none | Name of the VPC. |
| `subnet_cidr` | `string` | none | Main address range of the subnet. |
| `pods_cidr` | `string` | none | Secondary range for pod IPs. |
| `services_cidr` | `string` | none | Secondary range for service IPs. |

## Outputs

| Name | What it is |
|---|---|
| `network_id` | ID of the VPC. |
| `subnet_id` | ID of the subnet. |
| `pods_range_name` | Name of the pod range (`pods`). |
| `services_range_name` | Name of the service range (`services`). |

## Notes

- The two range names are typed once in a `locals` block and reused, so the outputs cannot point at the wrong range if the blocks are reordered.
- Rehearsal on 2027-01-01: apply took about 35 s and destroy about 43 s (2 resources each way). See `docs/PHASE6_PROOF.md`.

## Used by

`infra/live/dev/vpc`. The `gke` module takes its outputs.

## Check it

From this folder, inside the dev container:

```
terraform init -backend=false
terraform fmt
terraform validate
```

Status: validated and planned on 2027-01-01. Not applied yet unless `docs/PHASE6_PROOF.md` says so.
