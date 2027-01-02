# Build plan

Eight phases, no fixed dates. Do one phase at a time, check it passes, then move on. Commit small and often. If a phase runs long, let it: a finished smaller project beats a half-built big one.

## Phase 0: Setup
- [x] Laptop needs only VS Code with the Dev Containers extension, Docker Desktop and Git
- [x] Create the public GitHub repo `telemetry-platform-demo` and push this folder
- [x] Open the folder in the dev container (`.devcontainer/` uses the `ghcr.io/advay97/devbox` image). kind, kubectl, helm, terraform, terragrunt, gcloud, the ArgoCD CLI and Trivy are already inside. Python packages go in `.venv`
- [x] Make a GitHub Project board, one card per phase
- [x] Run `scripts/fetch_data.py` one source at a time, check each file (install `datasets` into `.venv` first if you want the prompt dataset)

Done when: `kind create cluster` works inside the container, `kubectl get nodes` shows it, data files exist in `data/raw/`, and the first commit is pushed.

## Phase 1: The app
- [x] `app/generator`: reads data, makes events, sends them to the scorer over HTTP
- [x] `app/scorer`: `/healthz`, `/metrics`, `/events` endpoint, scoring rules from the brief
- [x] Unit tests for the scoring rules, including false-positive checks
- [x] The scorer reads its list file paths from environment variables (for example `PHISHING_FILE`, `INJECTIONS_FILE`), so the files can be handed over differently later
- [x] A Dockerfile for each service and a `docker compose` file

Done when: `docker compose up` runs both services, the metrics counters go up, and the tests pass.

## Phase 2: Kubernetes and Helm
- [x] Helm chart in `charts/radar`, deploy to kind
- [x] Get the lists to the pods without real data in Git: `scripts/make_sample_lists.py` writes small synthetic lists into `charts/radar/files/`, and the chart turns them into a ConfigMap mounted at `/data` in both services. The real lists stay on the laptop (compose). Real data in the cluster comes in Phase 6 through a bucket
- [x] Init container on the generator that waits until the scorer answers `/healthz`, then break it on purpose and read the `Init:0/1` state
- [x] Readiness and liveness probes, CPU and memory limits, a horizontal autoscaler
- [x] Break things on purpose: a tiny memory limit, a bad image tag, a killed pod. Write what you saw and how you found it in `docs/break-fix-log.md`

Done when: each failure can be explained from `kubectl describe` and the logs.

## Phase 3: ArgoCD and GitOps
- [x] Install ArgoCD in kind
- [x] App of apps in `gitops/`
- [x] Change a value in Git and watch the sync. Roll a bad change back with Git, not kubectl

Done when: `kubectl apply` is never run by hand for the app.

## Phase 4: CI/CD with GitHub Actions
- [x] Test, build, scan with Trivy, push the images to GitHub Container Registry, update the image tag in `charts/radar/values.yaml` (the pipeline commits it, ArgoCD deploys it)
- [x] A real linter (ruff 0.17.7, real-mistake rules only, set in `ruff.toml`), run in CI next to the tests
- [ ] Optional: mirror to GitLab with a small `.gitlab-ci.yml`, to show the same pipeline on a second CI system

Done when: a code change reaches a running pod with no manual steps.
Checked on 2026-12-15: about 5 minutes from merge to ready pods (about 2 in the pipeline, about 3 waiting for ArgoCD to notice the commit).

## Phase 5: Observability and SRE habits
- [x] Prometheus and Grafana via Helm, one dashboard (request rate, errors, latency, SLO status)
- [x] SLO and alert rules in `observability/`
- [x] Inject a failure, let the alert fire, fix it, write `docs/postmortems/001.md`
- [x] Follow-up from the postmortem: make the SLI count failed sends as bad events, so a total outage shows up in the SLO
- [x] Follow-up from the postmortem: alert when the scorer has no ready pods

Done when: the postmortem can be walked through in about three minutes.
Re-tested on 2027-01-01 (UTC) after the fixes: a 4 min 28 s outage showed in the SLI and fired the new no-ready-pods alert.
Checked on 2026-12-18: the test outage lasted 7 min 11 s, the send-error alert fired about 3 minutes in, and about 450 events were lost. The SLO alerts stayed silent, which is the main finding.

## Phase 6: Cloud with Terraform and Terragrunt
- [x] FIRST: set a billing alert on the GCP project
- [x] Type the first Terraform module yourself (a VPC). Claude Code reviews it afterwards
- [ ] Modules: vpc, gke, iam, pubsub, bigquery. Terragrunt dev and prod folders, so one module serves both
  Progress 2027-01-01: `vpc` applied and destroyed once as a rehearsal. `iam`, `workload-identity`, `gke`, `bucket`, `bigquery` and `pubsub` are written, validated and planned (26 resources across 7 units, nothing applied). The `prod` folder is still empty.
- [ ] No Bigtable (no free tier), BigQuery does the storage. One cluster only. Do not click Upgrade on the trial
- [ ] A Cloud Storage bucket module, and a read-only identity for it through the iam module and Workload Identity (no stored keys). Publish the real lists to the bucket, then switch the chart from the ConfigMap to an init container that copies them from the bucket. Check the Cloud Storage free tier first
- [ ] App change so the cloud services are really used: the scorer publishes scored events to Pub/Sub (behind a setting, so local runs still work), and a BigQuery subscription stores them
- [ ] Chart changes: Kubernetes service accounts for Workload Identity, and the init container that copies the lists from the bucket
- [ ] Apply once, deploy through ArgoCD, take screenshots, run `terraform destroy` the same day
  Proof is collected in `docs/PHASE6_PROOF.md` as we go.

Done when: the destroy finished clean and the bill reads about zero.

## Phase 7: Polish and field guide
- [ ] Write `docs/FIELD_GUIDE.md` from the template, with real numbers and screenshots
- [ ] Build the interactive field guide in `docs/field-guide/` following `docs/field-guide/BLUEPRINT.md`. Propose the chapter list first and wait for approval
- [ ] README: what it is, a picture, how to run it, what I learned, what is next
- [ ] Turn on GitHub Pages for the guide, or pin the repo on the profile
- [ ] Branch ruleset for `main` (require pull requests and the CI checks), with a way for the pipeline's bot commit to get through

Done when: a stranger can run the project from the README in five commands.
