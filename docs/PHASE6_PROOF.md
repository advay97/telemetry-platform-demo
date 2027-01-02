# Phase 6 proof log

A running record of what was built on Google Cloud, with the evidence. Rules for this file:

- Every number here is measured or copied from a command. Planned values are marked "planned".
- No account, project or billing IDs, no emails, no tokens. IDs are written as `<PROJECT_ID>`, `<BILLING_ID>` and so on.
- Screenshots go in `docs/proof/phase6/` with the IDs blurred. Unblurred originals stay in `proof-raw/`, which Git ignores.
- Times are UTC unless stated.

## Tool versions (measured)

| Tool | Version | Where it came from |
|---|---|---|
| Google Cloud SDK (gcloud) | 595.0.0 | `gcloud --version` in the dev container ([screenshot](proof/phase6/06-gcloud-version-no-accounts.png)) |
| Terraform | 1.17.3 | `terraform version`, also in `/etc/devbox-versions.txt` |
| Terragrunt | 1.2.4 | `terragrunt --version`, also in `/etc/devbox-versions.txt` |
| Google provider | 8.12.0 | chosen by `terraform init` from `>= 8.12.0`, pinned by the lock file |

## Log

### 2027-01-01: account, budgets, login

| Step | What was done | Evidence |
|---|---|---|
| Trial account | A personal Google account with no earlier Google Cloud history started the free trial. Status read "Free trial account", $300 credit, 90 days remaining. The first account tried was refused because its trial was already used. | Screenshots: [trial status banner](proof/phase6/01-trial-status-banner.png), [new account with no billing account](proof/phase6/07-new-account-no-billing-account.png) |
| Signup and prepayment | The signup page said the trial carries no automatic charges. For this payment method it also required a one-time $30 prepayment before the trial credits turned on. The dialog says the prepayment is refundable if the billing account is closed. Paid 2027-01-01. The Billing overview then showed a $30.00 credit, no balance due, alongside the $300 trial credit. Refund: not yet requested (todo: record the date requested, the date it arrived, and the amount). | Screenshots: [welcome offer](proof/phase6/12-welcome-300-free-credits.png), [terms: no automatic charges](proof/phase6/09-signup-terms-no-automatic-charges.png), [prepayment dialog](proof/phase6/10-signup-prepayment-required.png), [billing overview after signup](proof/phase6/08-billing-overview-trial-credit.png) |
| Budgets | Two alert-only monthly budgets. `devbox-guard`: $1, counts cost after credits, so it only fires if real money is heading to the card. `devbox-credit-burn`: $10, counts cost before credits, so it shows how fast the trial credit is used. Both alert at 50%, 90% and 100%. | Screenshots: [budgets list, $0.00 of $1.00 and $0.00 of $10.00](proof/phase6/02-budgets-list.png), [alerts only](proof/phase6/05-budget-alerts-only.png), [credits subtracted](proof/phase6/03-budget-scope-credits-subtracted.png), [thresholds](proof/phase6/04-budget-alert-thresholds.png) |
| Login | `gcloud auth login` and `gcloud auth application-default login` from the dev container. Credentials live in the container home folder, outside the repo. | `gcloud auth list` showed one active account ([screenshot, email covered](proof/phase6/11-gcloud-login-and-auth-list.png)) |
| Project | Reused the project Google created at signup. `billingEnabled: true` confirmed with `gcloud billing projects describe`. | command output |
| APIs | Enabled compute, container, iam, pubsub, bigquery, storage, cloudresourcemanager and serviceusage with one `gcloud services enable` command. | "finished successfully" |
| State bucket | Created by hand in `us-central1` with uniform access, public access prevention and versioning on. Name is `radar-tfstate-<suffix>`. Created outside Terraform on purpose, so `terraform destroy` will not remove it. It is deleted by hand at the end. | `gcloud storage buckets create` output |

### 2027-01-01: first Terraform module and a rehearsal

| Step | What was done | Evidence |
|---|---|---|
| VPC module | `infra/modules/vpc`: one custom-mode network, one subnet with two secondary ranges (pods and services), range names defined once in `locals`. Four files typed by hand, one design fix (locals instead of list indexes) applied afterwards. | `terraform validate`: "Success! The configuration is valid." |
| Terragrunt | `infra/live/root.hcl` holds the state backend and provider settings. `infra/live/dev/vpc/terragrunt.hcl` holds the dev values. Project ID and bucket name come from environment variables. | `terragrunt plan`: 2 to add, 0 to change, 0 to destroy |
| Rehearsal apply | `terragrunt apply` at 00:56:08 and finished at 00:56:43. Network created in 11 s, subnet in 23 s. Total about 35 s. 2 added. | terminal output |
| Rehearsal destroy | `terragrunt destroy` at 00:57:09, finished 00:57:52. Subnet removed in 21 s, network in 22 s. Total about 43 s. 2 destroyed. | terminal output |
| What it proved | Login, APIs, remote state in the bucket, and a clean destroy all work end to end before the real run. A VPC and subnet are not billed as far as I know (not yet checked against the pricing page). | |

### 2027-01-01 evening: six more modules, Terragrunt units, and a plan of everything (nothing applied)

Times are UTC. Project ID and project number are masked as `<PROJECT_ID>` and `<PROJECT_NUMBER>`.

| What | Result |
|---|---|
| Rehearsal cleanup check | `gcloud compute networks list` after the rehearsal destroy showed only Google's built-in `default` network. `radar-dev` was gone. |
| Modules written | `gke`, `iam`, `workload-identity`, `bucket`, `bigquery`, `pubsub`. Each has `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`. |
| `terraform validate`, each module | All six: "Success! The configuration is valid." `gke` also shows one deprecation warning (see below). |
| Terragrunt units | Seven units under `infra/live/dev/`: vpc, iam, gke, workload-identity, bucket, bigquery, pubsub. Dependencies: gke needs vpc and iam; workload-identity needs gke and iam; bucket needs iam; pubsub needs bigquery and iam. |
| Multi-unit command | `terragrunt --help` lists `run` and no `run-all`. `terragrunt run --all plan` worked. |
| `terragrunt plan` on `iam` alone | 7 to add, 0 to change, 0 to destroy (3 service accounts, 4 node roles). |
| `terragrunt run --all plan`, all units | 7 of 7 succeeded in 38 s (04:32:34 to 04:33:12). Nothing was created. |
| Plan counts per unit | vpc 2, iam 7, bigquery 2, bucket 6, gke 2, pubsub 5, workload-identity 2. Total **26 to add, 0 to change, 0 to destroy**. |

Things the plan shows that are not real yet:
- Units that depend on others were planned with mock values (for example a fake node service account), because nothing is applied. Real values appear only on apply.
- The plan cannot tell us whether Google's Pub/Sub service account exists yet (needed for the BigQuery subscription), whether the bucket region is covered by the free tier, or how long the cluster takes to create. Those are checked on apply day.

Known warning (kept on purpose): the provider says `remove_default_node_pool` is deprecated on newer cluster versions (1.36.4+) and suggests omitting `initial_node_count` instead. The current form still plans fine. If apply complains, switch to the newer form.

### Mistakes and corrections (kept on purpose)

- I guessed the Google provider was on major version 7. `terraform init` installed 8.12.0, so the current major was 8.
- The first `versions.tf` had a syntax slip (`version >= "..."` instead of `version = ">= ..."`). Caught by reading the file and by `init`.
- Reading the two secondary range names back with list positions `[0]` and `[1]` would break silently if the blocks were reordered. Replaced with a `locals` block, so the names are typed once.
- Git commands were first run from a sub folder, so paths did not match. Run Git from the repo root.
- Command syntax: I had not confirmed `run --all` versus `run-all` for Terragrunt 1.2.4. Read `terragrunt --help`, then used `run --all`.

## Still to build

- [x] `gke` module (Standard zonal cluster, one node pool, Workload Identity on, deletion protection off): written, validated, planned
- [x] `iam` and `workload-identity` modules (service accounts, Workload Identity bindings, read-only bucket access, no stored keys): written, validated, planned
- [x] Cloud Storage bucket module for the real lists: written, validated, planned
- [x] `pubsub` and `bigquery` modules: written, validated, planned
- [ ] The app change that publishes to Pub/Sub (behind a setting), and the chart changes (service accounts, init container)
- [ ] Apply once, deploy through ArgoCD, capture the proof below, destroy the same day

## Proof to capture on apply day

Take each one before the destroy. Blur IDs, keep the unblurred original in `proof-raw/`.

- [ ] Billing overview before the apply: status, credit left, days left
- [ ] `terragrunt plan` summary and the `apply` summary with resource counts and timings
- [ ] `kubectl get nodes` and the cluster page in the console
- [ ] All ArgoCD apps Synced and Healthy on the cloud cluster
- [ ] Pub/Sub topic with message counts rising
- [ ] BigQuery table with a row count query and its result
- [ ] The init container copying the lists from the bucket (pod events or logs), no keys in the pod spec
- [ ] Workload Identity working: the pod reads the bucket with no key file
- [ ] Grafana dashboard against the cloud cluster
- [ ] Budgets page during and after the run
- [ ] `terragrunt destroy` summary, then `gcloud container clusters list`, `gcloud compute instances list` and `gcloud compute networks list` showing nothing left
- [ ] Billing report the day after: cost in dollars, and whether any real charge appeared
