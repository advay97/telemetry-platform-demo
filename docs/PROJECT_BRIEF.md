# Project brief: Shadow AI Radar

## One-liner
A small platform that watches fake browser activity and flags risky AI use, phishing visits and prompt injection, and runs like a real service: containers, Kubernetes, GitOps, CI/CD, Terraform, dashboards and an SLO.

## The story (30 seconds)
People paste work into AI chat sites all day. Companies often cannot see which AI tools staff use or what leaves the building. This project simulates browser events and scores each one. Around it sits the part I actually care about: a platform that deploys itself, is observable, and has a reliability target.

## Why this project
It sits where browser security telemetry and AI runtime security meet. It is also a hands-on place to use GKE, Terraform and Terragrunt, ArgoCD, CI/CD and SRE habits together.

## What it is NOT
It is not a security product. Detection is rules and keyword matching. The value is the platform, not the detection.

## Event types
- `page_visit`: domain, user, time. Bad if the domain is on the phishing list.
- `ai_prompt`: AI tool domain, tool status (approved, unreviewed, blocked), prompt text. Risky if the text has a fake secret shape or matches a known injection example.

## Scoring (v1)
| Condition | Score | Label |
| --- | --- | --- |
| Domain in phishing list | 90 | phishing |
| AI tool is blocked | 70 | blocked_tool |
| AI tool is unreviewed | 30 | unreviewed_tool |
| Prompt has secret pattern | 85 | data_leak |
| Prompt similar to injection example | 80 | prompt_injection |
| Otherwise | 0 | ok |
Highest score wins. Keep it simple and testable.

## Reliability target (SLO)
99% of events are scored within 2 seconds of being produced, measured over a rolling window. Alert when the error budget burns fast.

## Architecture
Generator -> queue (local: Redis or in-process; cloud: Pub/Sub) -> Scorer -> storage (local: SQLite or files; cloud: BigQuery) -> Grafana. Prometheus scrapes both services. Git is the source of truth; ArgoCD deploys; GitHub Actions builds and scans images.

## Success looks like
- `make up` brings the whole thing up on a laptop.
- A commit becomes a scanned image and a new pod with no manual steps.
- A dashboard shows event rate, risk labels, scoring latency and SLO status.
- One real postmortem for an injected failure.
- One cloud run on GCP free trial, then everything destroyed.
- `docs/FIELD_GUIDE.md` with diagrams and my own measured numbers.
