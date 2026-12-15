# Rebuild the local cluster from nothing

Everything here runs in the dev container terminal (the prompt starts with
`(.venv) vscode`), with Docker Desktop running. Check each step before the next.

## 1. Cluster and images

```
kind create cluster --name radar
kubectl get nodes
docker images | grep radar
```

If the two images are missing, build them. The folders are the same ones that
`compose.yaml` builds from. This line has not been re-tested:

```
docker build -t radar-scorer:0.1.0 app/scorer
docker build -t radar-generator:0.1.0 app/generator
```

Load them into the cluster, then check they arrived:

```
kind load docker-image radar-scorer:0.1.0 radar-generator:0.1.0 --name radar
docker exec radar-control-plane crictl images | grep radar
```

ArgoCD only deploys YAML from Git. It does not build or fetch these images, so
they must already be on the node.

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
