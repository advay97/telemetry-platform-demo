# Keeping it free (checked Dec 9, 2026; recheck before signing up)

| Piece | Free plan | Watch out for |
| --- | --- | --- |
| Local tools (VS Code, kind, kubectl, Helm, ArgoCD, Prometheus, Grafana OSS, Terraform CLI, Terragrunt, Trivy) | Free on a laptop | Docker Desktop has company licensing. Personal learning use is fine. |
| GitHub repo and Actions | Standard runners free for public repos | Keep the repo public |
| GitHub Container Registry | NOT VERIFIED | Check GitHub packages billing page first |
| GCP Free Trial | $300 credit, 90 days, card required | Never click Upgrade. Without upgrading, the trial account closes at day 90 or when credit runs out |
| GKE | One free cluster per month (Autopilot or zonal Standard) | Covers the cluster charge only, not the machines |
| Pub/Sub | 10 GiB per month | |
| BigQuery | 1 TiB queries, 10 GiB storage per month | Avoid SELECT * on big tables |
| Cloud Storage | 5 GB, US regions us-east1, us-west1, us-central1 | Put Terraform state there |
| Artifact Registry | 0.5 GB | Use GitHub's registry instead |
| Bigtable | No free tier found | Not used in this project |
| Grafana Cloud (optional) | 10k series, 50 GB logs, 14 days, 3 users | Not needed |

Order of work: laptop first (always free), then one cloud run, then destroy.
Every cloud step: billing alert first, `terraform destroy` last.

## Checked on 2027-01-01 (GCP trial signup)

- The trial showed $300 in credit and 90 days. A first Google account had already used its trial and was not eligible; a second personal account was.
- Signup asked for a one-time $30 prepayment on the card. It appears as a credit, with a "Request a refund" button. The dialog said it is refundable if the billing account is closed. Whether the refund really arrives is not known yet. The result will be recorded in `docs/PHASE6_PROOF.md`.
- Budget alerts only notify. They do not stop spending, and they can lag by up to about a day.
- Not re-checked: whether `us-central1` still counts for the Cloud Storage free tier, and the price of the node machines.
