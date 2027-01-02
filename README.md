# telemetry-platform-demo (Shadow AI Radar)

A free portfolio project: a small platform that scores fake browser events for
risky AI use, phishing visits and prompt injection. It is deployed with
Kubernetes, ArgoCD, GitHub Actions and Terraform, with Prometheus and Grafana
on top. The detection logic is simple rules, not machine learning.

All data is public or fake. Nothing here comes from any employer or client.

## Status (1 January 2027)

| Phase | What | State |
|---|---|---|
| 0 | Setup, dev container, data | Done |
| 1 | The app (generator and scorer) | Done |
| 2 | Kubernetes and Helm on kind | Done |
| 3 | ArgoCD and GitOps | Done |
| 4 | CI/CD with GitHub Actions | Done |
| 5 | Observability and SRE (Prometheus, Grafana, SLO, postmortem) | Done |
| 6 | Cloud with Terraform and Terragrunt on GCP | In progress: modules written and planned, one rehearsal applied and destroyed, full apply not done yet |
| 7 | Polish and field guide | Not started |

## Where things are

```
app/generator, app/scorer   the two Python services
charts/radar                Helm chart
gitops/                     ArgoCD Applications (app of apps)
observability/              Prometheus rules and the Grafana dashboard
infra/                      Terraform modules and Terragrunt units (see infra/README.md)
scripts/                    data download and event generation
docs/                       plan, decisions, break-fix log, postmortem, proof
```

## Read next

- `docs/PLAN.md`: the phases and what is checked off.
- `docs/PROOF.md`: screenshots and records for each phase.
- `docs/postmortems/001.md`: a deliberate outage, what the monitoring missed, and the fixes.
- `docs/break-fix-log.md`: things I broke on purpose or by accident, and how I found them.
- `docs/DECISIONS.md`: choices that changed the plan, and why.
- `docs/REBUILD.md`: how to rebuild the local cluster, and the cloud steps.

A full run-it-yourself guide and the write-up come in Phase 7.
