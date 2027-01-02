# Rebuild the local cluster from nothing

Everything here runs in the dev container terminal (the prompt starts with
`(.venv) vscode`), with Docker Desktop running. Check each step before the next.

## 1. Cluster

```
kind create cluster --name radar
kubectl get nodes
```

The images are not built or loaded by hand any more. The chart points at
public images in GitHub's container registry
(`ghcr.io/advay97/radar-scorer` and `radar-generator`, tagged with a commit
hash), and the cluster pulls them when ArgoCD deploys the chart. This worked
on the running cluster after the pipeline changed the tag. It has not been
tried on a brand new cluster yet.

For work without internet, build the images with `docker compose build` and
point the chart at local names. That path is not tested.

## 2. ArgoCD, pinned to v3.6.6

```
kubectl create namespace argocd
curl -sSL -o /tmp/argocd-install.yaml https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.6/manifests/install.yaml
kubectl apply -f /tmp/argocd-install.yaml -n argocd --server-side --force-conflicts
kubectl get pods -n argocd
```

Wait until all seven pods are `1/1 Running`. `--server-side` is needed because
some ArgoCD CRDs are too big for a normal client-side apply.

## 3. The one hand-applied file

```
kubectl apply -f gitops/root.yaml
kubectl get applications -n argocd -w
```

After this everything comes from Git. `root` creates `radar` and
`metrics-server` from the files in `gitops/apps/`. Expect `radar` to be
`Degraded` for a short while until metrics-server is up, then `Healthy`.

## 4. The ArgoCD page (optional)

```
kubectl port-forward svc/argocd-server -n argocd 8080:443
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

Open `https://localhost:8080`, user `admin`. Do not save or share the
password.

## Tear down

```
kind delete cluster --name radar
```

## Known traps

- `kind load` can fail with `content digest ... not found` for images that
  are published for several CPU types. Our own images load fine. See entry 1 in
  `docs/break-fix-log.md` for the metrics-server image stall.
- `kubectl` in Git Bash on Windows is the wrong terminal. See entry 12.

---

# Rebuild the cloud part (Phase 6)

Not applied yet as a whole. The steps below are the plan, checked against what
ran on 2027-01-01 (login, project, state bucket, and the `vpc` rehearsal).
All commands run in the dev container terminal. Values in angle brackets are
yours and are never committed.

## A. Google Cloud account

Use a personal account that is still eligible for the free trial. Never click
Upgrade. Set alert-only budgets before creating anything. Details and
screenshots: `docs/PHASE6_PROOF.md`.

## B. Log in and pick the project

```
gcloud auth login
gcloud auth application-default login
gcloud config set project <PROJECT_ID>
gcloud billing projects describe <PROJECT_ID>     # billingEnabled should be true
gcloud services enable compute.googleapis.com container.googleapis.com iam.googleapis.com pubsub.googleapis.com bigquery.googleapis.com storage.googleapis.com cloudresourcemanager.googleapis.com serviceusage.googleapis.com
```

## C. State bucket (by hand)

Create a bucket with a random suffix, uniform access, public access blocked and
versioning on, in `us-central1`. For example with `gcloud storage buckets create`
and `gcloud storage buckets update --versioning`. (These exact commands have
not been re-run from this page.)

```
export GCP_PROJECT_ID=<PROJECT_ID>
export TF_STATE_BUCKET=<your state bucket name>
```

## D. Preview, then build

```
cd infra/live/dev
terragrunt run --all plan
terragrunt run --all apply
```

## E. Deploy the app

Connect `kubectl` to the new cluster and point ArgoCD at this repo, as in steps
2 and 3 above. The chart changes for Workload Identity and the bucket init
container are not written yet.

## F. Tear down

```
cd infra/live/dev
terragrunt run --all destroy
gcloud container clusters list
gcloud compute instances list
gcloud compute networks list
gcloud compute disks list
```

Everything except the default network should be gone. Then delete the state
bucket by hand, and check the billing report the next day.
