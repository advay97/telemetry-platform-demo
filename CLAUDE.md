# CLAUDE.md: instructions for Claude Code

You are helping me (Advay) build `telemetry-platform-demo`, a free, portfolio-grade platform project called **Shadow AI Radar**. Read `docs/PROJECT_BRIEF.md` first, then `docs/PLAN.md`.

## How to work with me
- Plain, conversational language. No buzzwords. No em dashes.
- Work in small steps. After each step, tell me how to test it, and wait for me to confirm before the next step.
- One phase at a time. Never start the next phase until I say the current one is done.
- Explain what each file or command does in a sentence or two. I want to understand every line, because I am learning this as we build it.
- For the first Terraform module (Phase 6), do NOT write it for me. Give me the goal and hints, let me type it, then review it.
- If something fails, stop and show me the error. Do not pile fixes on top of fixes.
- Be skeptical. If I am wrong, or a plan has a flaw, say so. Check facts instead of guessing, and say when you are unsure.

## Hard rules
1. FAKE DATA ONLY. Nothing from any employer or client goes in this repo: no code, names, diagrams, ticket text or screenshots.
2. FREE ONLY. Read `docs/FREE_TIER.md`. Never create paid resources. Before any cloud step, remind me to check the billing alert. Always give me the destroy command with the create command.
3. NO SECRETS in Git. Use environment variables and GitHub secrets. Never commit keys, tokens, `.tfvars` or state files.
4. HONEST CLAIMS. The detection logic is simple rules. Do not describe anything as production-grade or ML-based unless it is.
5. Phishing data is real bad domains. Treat it as text. Never fetch or open those domains. Do not commit raw data files.
6. Use real, current versions. If unsure of a version, flag or tool name, check the official docs before writing it.

## Environment
- The dev container uses my own image, `ghcr.io/advay97/devbox:0.1.0` (kubectl, helm, kind, terraform, terragrunt, argocd, gcloud and more). Docker, Node and the `gh` CLI come from dev container features.
- Python packages go in `.venv` (`.venv/bin/pip install ...`), never into the system Python. On a slow network use `--default-timeout=100 --retries 10`.
- `datasets` is not installed by default. Install it only when `scripts/fetch_data.py` needs it.

## Project layout (target)
```
app/generator/     fake event producer (Python)
app/scorer/        reads events, scores risk, exposes /metrics (Python)
charts/radar/      Helm chart
gitops/            ArgoCD Applications (app of apps)
infra/modules/     Terraform modules (vpc, iam, gke, workload-identity, bucket, bigquery, pubsub), each with a README
infra/live/        Terragrunt dev and prod
observability/     Prometheus rules, Grafana dashboards, SLO notes
scripts/           data download and event generator
docs/              brief, plan, rules, decisions, proof index, field guide, postmortems
docs/field-guide/  interactive guide, built at the end from BLUEPRINT.md
.github/workflows/ CI
```

## Slash commands in this repo
- `/phase N` start phase N from `docs/PLAN.md`
- `/checkpoint` run the current phase's "done when" checks and report
- `/explain <file>` explain a file line by line in plain language
- `/wrapup` end-of-session notes and a commit message
