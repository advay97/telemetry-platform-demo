# Proof index

One page that points at the evidence for each phase: screenshots, logs and
written records. Screenshots live in `docs/proof/phaseN/`. The Phase 6 log
(`docs/PHASE6_PROOF.md`) has its own tables with measured numbers.

## Rules for this folder

- Fake data only. Nothing from any employer or client.
- A caption says only what the picture shows. Where I could not tell something
  from the picture, the caption says so.
- Screenshots are cropped or covered where they showed private details
  (browser toolbars, profile panels, account details, card details). The
  uncropped originals stay on my laptop in `proof-raw/`, which is ignored by Git.
- Some screenshots were taken but are not published here, for example settings
  pages of my accounts. That is on purpose.
- Times in the Phase 5 notes are from the postmortem, which is the reference.

## Phases 0 to 2: setup, the app, Kubernetes and Helm

No screenshots. The evidence is written down:

- The ticked boxes and "Done when" lines in `docs/PLAN.md`.
- `docs/break-fix-log.md`, entries 1 to 8: a stuck metrics-server, a stale
  `--set` value, autoscaler timing, an OOMKilled pod, a refused upgrade, a bad
  image tag, killing the only scorer pod, and an init container waiting for a
  scorer that was not there. Each entry says what I saw, how I found it and
  what fixed it.
- The scoring rules and their tests: `app/scorer/rules.py` and
  `app/scorer/test_rules.py`.

## Phase 3: ArgoCD and GitOps

| Evidence | What it shows |
|---|---|
| [ArgoCD right after install](proof/phase3/01-argocd-fresh-install-no-apps.png) | ArgoCD v3.6.6 opened through a local port-forward, with no applications yet. This is the starting point before the app of apps was applied. |

Also: `docs/break-fix-log.md` entries 9 to 12 (an app Degraded because the
autoscaler had no metrics, a bad change that was Synced but not healthy and was
undone with Git, self-heal reverting a manual change, small setup traps), and
the rebuild steps in `docs/REBUILD.md`.

## Phase 4: CI/CD with GitHub Actions

| Evidence | What it shows |
|---|---|
| [First publish run failed](proof/phase4/01-first-publish-failed.png) | CI run for the merge of PR #14 on `main`. `test` and both scans passed, `publish (generator)` failed with exit code 1, and `publish (scorer)` was cancelled because of it. Total 1 min 45 s. Explained in break-fix entry 15. |
| [Both images published](proof/phase4/02-images-published-to-ghcr.png) | The two packages, `radar-scorer` and `radar-generator`, listed as published after the re-run. Cropped to the package list. |
| [Lint gate test: the change](proof/phase4/03-lint-gate-test-change.png) | A branch (`add-lint`) with one commit that adds an unused `import os` on purpose to `app/scorer/rules.py`. |
| [Lint gate test: CI fails](proof/phase4/04-lint-gate-test-ci-fails.png) | The pull request run for that change. `test` failed after 8 s (exit code 1), and the scan, publish and update-tag jobs were skipped. The linter stopped the change. |

Also: `docs/DECISIONS.md` entries 1 and 2 (pinning actions to commit hashes,
skipping the pipeline for docs-only pushes), break-fix entries 13 to 15, and
the timing note in `docs/PLAN.md` (about 5 minutes from merge to ready pods,
checked on 2026-12-15).

## Phase 5: observability and SRE habits

The story is in `docs/postmortems/001.md`. The screenshots follow it in order.

**Before the first outage test (18 December 2026)**

| Evidence | What it shows |
|---|---|
| [Prometheus targets](proof/phase5/01-prometheus-targets-up.png) | Target health page with the ServiceMonitor targets listed, each `1 / 1 up` (CoreDNS `2 / 2`). The top of the list is cut off, so the app's own targets are not in this picture. |
| [Events scored per second](proof/phase5/02-events-scored-rate.png) | `sum(rate(radar_events_scored_total[1m]))` over an hour: about 5 per second, with a few short dips. I did not record the cause of the dips. |
| [Alert rules before the fix](proof/phase5/03-alert-rules-before-fix.png) | Rule health page filtered on "radar": four alerts (`RadarSLOFastBurn`, `RadarSLOSlowBurn`, `RadarGeneratorSendErrors`, `RadarPodRestarting`) and four recording rules for the SLI. |
| [Grafana dashboard](proof/phase5/04-grafana-dashboard-before-outage.png) | "Shadow AI Radar: overview": SLI 100.00%, error budget burn 0.0, events per second by label, lag percentiles, generator sends by result. |

**The first outage test (scorer scaled to zero, 7 min 11 s)**

| Evidence | What it shows |
|---|---|
| [Alert firing, SLO still green](proof/phase5/05-outage1-alert-firing-slo-still-green.png) | Left: `RadarGeneratorSendErrors` firing (value about 0.138, more than 5% of sends failing). Right: the Grafana SLI panel still at 100.00%. This is the main finding of postmortem 001: the SLO could not see a total outage. |
| [Alert pending, then firing](proof/phase5/06-outage1-alert-pending-then-firing.png) | The `ALERTS` series for the send-error alert: pending first, then firing, then gone. The postmortem's pending, firing and resolved times were read from this graph. |

**After the fixes (PR #34), and the retest on 1 January 2027 UTC**

| Evidence | What it shows |
|---|---|
| [Alert rules after the fix](proof/phase5/07-alert-rules-after-fix.png) | `radar-alerts` now has five alerts, all inactive. The new one is `RadarScorerNoReadyPods`. |
| [SLI during the retest](proof/phase5/08-retest-sli-drops.png) | `radar:event_lag_good:ratio_rate5m` falls from about 1.0 to 0.00 during the 4 min 28 s outage and recovers. Before the fix the same query returned no data. The single 0.00 step is the one the postmortem lists as unexplained. |
| [New alert firing](proof/phase5/09-retest-no-ready-pods-firing.png) | During the retest `RadarScorerNoReadyPods` is firing and `RadarGeneratorSendErrors` is pending. |
| [Why the slow-burn alert went pending](proof/phase5/10-retest-prometheus-history-too-short.png) | `count_over_time(radar:event_lag_good:ratio_rate5m[6h])` climbs from 0 to about 48. A full 6 hours would be 720, so the "6 hour" window had about 24 minutes of data. This explains the slow-burn alert in the postmortem. |

Also: `docs/break-fix-log.md` entries 16 to 19 (failed sends at generator
start, the monitoring app not rendering, Grafana slow to start, a stuck p99),
and the measured lines in `docs/PLAN.md` under Phase 5.

## Phase 6: cloud with Terraform and Terragrunt

See `docs/PHASE6_PROOF.md`. It has the account and budget setup, tool versions,
the rehearsal apply and destroy (with timings), the plan of all modules
(26 resources, nothing applied yet) and the list of proof to capture on apply day.
Screenshots: `docs/proof/phase6/`.

## Gaps, stated plainly

- No screenshots for Phases 0 to 2, and only one for Phase 3.
- The retest screenshots do not show the exact moment `RadarScorerNoReadyPods`
  started firing. The postmortem says so too.
- Phase 7 (README picture, field guide, GitHub Pages, branch ruleset) has not
  been done, so it has no evidence yet.
