# Field guide (fill in at the end; copy to FIELD_GUIDE.md)

Every claim must be checked against the code. Numbers come from my own runs.

## 1. What it is
Three sentences. The Shadow AI Radar story.

## 2. The picture
```mermaid
flowchart LR
  Dev[Laptop and VS Code] --> Git[GitHub repo]
  Git --> CI[GitHub Actions]
  CI --> Reg[Image registry]
  Git --> Argo[ArgoCD]
  Reg --> K8s[Kubernetes]
  Argo --> K8s
  K8s --> Prom[Prometheus and Grafana]
  TF[Terraform and Terragrunt] --> Cloud[GKE, Pub/Sub, BigQuery]
```

## 3. Follow one event
```mermaid
sequenceDiagram
  participant G as Generator
  participant Q as Queue
  participant S as Scorer
  participant D as Storage
  participant M as Grafana
  G->>Q: event
  Q->>S: event
  S->>S: score
  S->>D: save result
  S->>M: metrics
```

## 4. How each part works
One short paragraph per part, with its folder.

## 5. What it accomplishes
SLO, events per second, scoring time, cost this month (should be $0), link to the postmortem.

## 6. Data
Sources, licenses, fake-data promise.

## 7. Run it yourself
Five commands, clone to dashboard.

## 8. Not built / next
Service mesh, real ML detection, Bigtable.

## Credits
Data sources. Anything I took inspiration from.
