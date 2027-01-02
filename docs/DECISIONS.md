# Decisions

Short records of choices that changed the plan, and why.

## 1. Pin third-party GitHub Actions to full commit hashes

Date: 2026-12-15

**First plan.** Use well-known actions by version tag (for example
`actions/checkout@v7.0.1`) and run the Trivy image scanner through its
official action, also by version tag.

**What we found.** A version tag is only a label that its owner can move.
In March 2026, attackers used stolen credentials to move most of the version
tags of Trivy's GitHub Action to malicious code that stole secrets from the
pipelines that ran it. Any workflow that referenced those tags ran the bad
code. A full commit hash cannot be moved, so workflows pinned to one were
not affected.

**What we do now.**
- Every third-party action in `.github/workflows/` is pinned to a full commit
  hash, with the human-readable version in a comment next to it.
- Trivy will run through its action pinned to a release marked immutable, not by
  downloading and running a script.
- Workflows get a read-only token by default and ask for more only in the
  job that needs it.
- To update an action, look up the new release, check its commit hash, and
  change the hash and the comment together in one reviewed pull request.

**Cost.** Hashes are harder to read and need a manual bump. We accept that
for a pipeline that will hold a registry token.

Sources:
- Aqua Security's account of the incident: https://www.aquasec.com/blog/trivy-supply-chain-attack/
- GitHub's guidance on using third-party actions: https://docs.github.com/en/actions/reference/security/secure-use#using-third-party-actions

## 2. Skip the pipeline for pushes that only change docs

Date: 2026-12-15

**Problem.** Every push to `main` ran the whole pipeline: build, scan, publish
new images with a new tag, commit the tag, and let ArgoCD roll the pods. A
change to a Markdown file produced new pods with identical code.

**Decision.** The push trigger ignores changes under `docs/` and Markdown
files in the repo root. If a push changes any other file, the full pipeline
runs. Pull requests are not filtered, so they always run the tests and the
scan.

**Cost.** A path filter that skips a workflow leaves its checks "Pending".
That blocks merging if a branch rule later requires those checks on pull
requests. The filter is only on the push trigger for that reason, and it must
not be added to the pull request trigger once checks are required.

Checked on 2026-12-15: a docs-only merge to `main` started no workflow run,
and the pods kept their age.

Source: GitHub's workflow syntax reference for `paths-ignore`.

## 3. A Standard zonal GKE cluster, not Autopilot

Date: 2027-01-01

**Choice.** One Standard cluster in a single zone (`us-central1-a`), one node
pool, Workload Identity on.

**Why.** The free GKE credit covers the cluster management fee for one zonal or
Autopilot cluster, so both cost the same there. The nodes are billed against
the trial credit either way. I picked Standard because I believe Autopilot
limits node-level agents such as node-exporter. I have not confirmed that.

**Cost.** Nodes run whether or not anything uses them, so the cluster must be
destroyed the same day. The machine size and node count (3 of `e2-standard-2`)
are a starting guess and were not priced or measured yet.

## 4. One service account per job, and a separate Workload Identity module

Date: 2027-01-01

**Choice.** Three service accounts (nodes, generator, scorer), no keys. Each app
account gets access on one resource only: read on the lists bucket, and publish
on the events topic for the scorer alone. The bindings that let Kubernetes
service accounts use them live in their own small module.

**Why.** A narrow grant limits what a stolen pod could do. The bindings are
separate because the identity pool they name is created together with the
cluster, so they must be applied after it. I believe Google rejects a binding
made before the pool exists, but I did not test that.

## 5. Store scored events through Pub/Sub and BigQuery, without the raw text

Date: 2027-01-01

**Choice.** The scorer will publish each scored event (id, time, user, type,
domain, tool status, score, label) to a topic. A BigQuery subscription writes
the messages into a table. The prompt text is not published.

**Why.** The project brief describes a queue and a database, but the app sends
events straight from the generator to the scorer. Using the cloud pieces for
real is more honest than creating them empty. Leaving out the text keeps
prompts out of storage.

**Cost.** An app change behind a setting, new Python dependencies (image size
and scan results must stay clean), and a message shape that has to match the
table exactly. Not built yet.

## 6. Apply and destroy in one sitting

Date: 2027-01-01

**Choice.** Nothing stays running overnight. If a session ends mid-build, destroy
first and rebuild the next morning.

**Why.** Running nodes use trial credit, and a rebuild from zero is itself proof
that the code is repeatable. The state bucket is created by hand and deleted
by hand at the very end, so `destroy` cannot remove the record of what it built.

**Cost.** Each rebuild takes time. Disks and load balancers can survive a
cluster delete, so every destroy is followed by a check for leftovers.
