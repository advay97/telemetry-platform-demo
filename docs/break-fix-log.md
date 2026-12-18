# Break and fix log

Each entry: what I saw, how I found the cause, what fixed it, and what I
would do differently. Entries 1 to 12 happened on the local kind
cluster. Entries 13 to 16 come from the CI pipeline. Entries 17 and later
come from Phase 5 (monitoring).

## 1. metrics-server stuck in ContainerCreating

**What I saw.** After `helm install metrics-server`, the rollout timed out
and `kubectl top pods` said `Metrics API not available`. The pod sat in
`ContainerCreating` for more than 6 minutes.

**How I found it.** `kubectl describe pod` showed only two events: the pod
was scheduled, then `Pulling image ...`. Nothing after that, no error. The
logs said the container was still waiting to start. A `curl` from inside the
kind node returned `HTTP/2 401` from the registry, which means the node could
reach it. Measuring `/var/lib/containerd` twice, 20 seconds apart, showed
1332 MB then 1333 MB, so nothing was downloading.

**What did not work.** `docker pull` on my side worked fine, but
`kind load docker-image` and `kind load image-archive` both failed with
`content digest ... not found`. This image is published for several CPU
types, and the load path choked on that. My own images loaded fine because
I built them locally for one platform.

**Fix.** Restarting containerd inside the node
(`docker exec radar-control-plane systemctl restart containerd`) cleared the
stall. The pull then finished and the pod became ready. My best guess is that
the failed import attempts left containerd stuck, but I did not prove that.

**Lesson.** A pod that sits in `ContainerCreating` with a `Pulling` event
and nothing else is a download problem, not a config problem. Measure whether
bytes are still moving before deciding it is slow.

## 2. helm upgrade kept an old --set value

**What I saw.** I raised the generator rate for a load test with
`helm upgrade radar charts/radar --set generator.rate=50`. Later I ran a plain
`helm upgrade radar charts/radar` expecting the rate to go back to 5. CPU
stayed high and the autoscaler never scaled down.

**How I found it.** `kubectl get deploy radar-generator -o jsonpath=...`
printed `RATE` as 50, and the generator pod was still the old one.
`helm get values radar` listed `generator: rate: 50` under USER-SUPPLIED
VALUES. This is Helm v4.3.3, and it kept the earlier override.

**Fix.** `helm upgrade radar charts/radar --reset-values`, then
`helm get values radar` printed `null`.

**Lesson.** A `--set` on a live release is state that exists only in the
cluster. The file in Git said 5 while the cluster ran 50. Check
`helm get values` after any manual override. This is the same hidden-state
problem that ArgoCD in Phase 3 is meant to remove. I had also assumed the
older Helm 3 behaviour without checking the version, which was my mistake.

## 3. Autoscaler timing

**What I saw.** After raising the rate to 50 events per second, the first
HPA reading was 42% of the CPU request, below the 70% target. Fifteen seconds
later it read 140%.

**How I found it.** `kubectl get hpa -w`. The early number averaged over a
window that still included the quiet period before the generator restarted.
The scorer went from 1 to 2 pods, then to 3, and the load per pod fell to
about 50 to 58%. `kubectl describe hpa` listed the two `SuccessfulRescale`
events, and their ages matched the pod ages.

**Scale down.** After I put the rate back to 5, usage fell to about 9 to 10%
across 3 pods within a minute, but the pod count stayed at 3 for roughly
4 to 5 minutes, then went 3, 2, 1. At 1 pod the reading was 20%, the same as
the starting reading at 5 events per second.

**Lesson.** The first number after a change is not the real number. Wait a
couple of readings before judging. The slow scale-down is deliberate, so
it does not flap.

## 4. Memory limit too small (OOMKilled)

**What I did.** On purpose, I lowered the scorer's memory to a 10Mi request
and a 20Mi limit with `kubectl set resources`. Its normal use is about 37 to
38Mi (from `kubectl top pods`). My first try, a 20Mi limit with the old 64Mi
request, was refused by the API server before anything ran, because a limit
cannot be lower than the request.

**What I saw.** The new pod went `Running`, then `OOMKilled` within 3 seconds,
then `CrashLoopBackOff`. The wait between restarts kept growing. After about
15 minutes it had restarted 7 times.

**How I found it.** `kubectl describe pod` showed `Last State: Terminated`,
`Reason: OOMKilled`, `Exit Code: 137`, started 05:58:32 and finished 05:58:34.
Exit code 137 is 128 plus 9, the kill signal.

**What stayed up.** The old pod kept running the whole time with 0 restarts.
A rolling update only removes the old pod after the new one is ready, and the
new one never was. The bad change did not take the service down.

**Lesson.** A CPU limit slows a container down. A memory limit kills it.
Set limits from measured use, with headroom.

## 5. helm upgrade refused to undo a manual change

**What I saw.** I ran `helm upgrade radar charts/radar` to put the memory
values back. It failed with `conflict occurred while applying object ...
conflicts with "kubectl-set"`, listing `limits.memory` and `requests.memory`.
Nothing was reverted. `helm history` recorded revision 8 as `failed`.

**Cause.** Helm 4 uses server-side apply, which tracks which tool owns each
field. `kubectl set resources` had become the owner of the two memory fields,
and Kubernetes would not let Helm take them back without being told to.

**Fix.** `helm upgrade radar charts/radar --force-conflicts`. I found the
flag name in `helm upgrade --help` and not from memory. Afterwards the
Deployment showed 192Mi and 64Mi again, and `helm history` showed revision 9
as `deployed`. I had also predicted that a plain upgrade would work, which
was wrong.

**Lesson.** Do not change a Helm-managed object by hand. If it happens, Helm
may refuse to fix it, and the error tells you who owns the field. In Phase 3,
ArgoCD will also own these fields, so a manual `kubectl` change there will
fight the sync.

## 6. Image tag that does not exist (ErrImagePull, ImagePullBackOff)

**What I did.** On purpose, through Helm:
`helm upgrade radar charts/radar --set scorer.image.tag=9.9.9`.

**What I saw.** Helm printed `STATUS: deployed` and `Upgrade complete`, but
the new pod went `ContainerCreating`, `ErrImagePull`, then `ImagePullBackOff`
and kept alternating. The old pod stayed `Running` with 0 restarts.

**How I found it.** `kubectl describe pod <name>`, Events section:
`Failed to pull image "radar-scorer:9.9.9" ... "docker.io/library/radar-scorer:9.9.9":
pull access denied, repository does not exist or may require authorization`.
The image name has no registry in front, so Kubernetes added
`docker.io/library/` itself. `ErrImagePull` is the moment a pull fails and
`ImagePullBackOff` is the growing wait before the next try. The same
message appears for a missing tag, a typo, or a private repo, so the text
alone does not say which. It was a network refusal, not a stall: the registry
answered every attempt quickly, unlike the metrics-server case where nothing
came back at all.

**Fix.** `helm rollback radar 9`. This created revision 11 as a copy of
revision 9 and left revision 10 in the history. `helm get values` showed
`null` afterwards.

**Lessons.**
- A green `helm upgrade` only means the objects were accepted. Add `--wait`
  in CI so a release with unhealthy pods fails the pipeline.
- The same error appears when the tag is right but the image was never
  loaded into kind with `kind load docker-image`.

## 7. Killing the only scorer pod

**What I did.** With one scorer pod and the generator running at 5 events per
second, I ran `kubectl delete pod -l app=scorer --wait=false`.

**What I saw.** The old pod went `Terminating` and, in the same second, a new
pod was created by the same ReplicaSet (same hash in the name, new random
suffix). It reached `Running` after 1 second but only `1/1` ready after about
6 seconds. The old pod ended as `Completed`, a clean shutdown.

**What it cost.** The generator log showed 9 `Connection refused` lines and
1 `timed out`. Its counter read `ok 13890` and `error 10`, so 10 events were
lost, about 0.07%. The generator does not retry or catch up, so they are gone.
The one timeout probably held the sender for its full 5 second timeout, which
fits the roughly 6 second gap, but I did not measure that.

**Lesson.** Kubernetes recreates a deleted pod by itself, but a service with
one replica has a short hole while the new one becomes ready. A second
replica, a client retry, or both would close it. This is something to decide
when we set the SLO in Phase 4: either run at least 2 scorer replicas, or
accept and measure a small loss during restarts.

## 8. Init container waiting for a scorer that is not there

**What I did.** `kubectl scale deployment radar-scorer --replicas=0`, then
deleted the generator pod so a new one had to start.

**What I saw.** The new generator pod sat at `Init:0/1` (0 of 1 init
containers finished). The main container never started. It stayed that way
for about 2 minutes 23 seconds.

**How I found it.** `kubectl logs deploy/radar-generator -c wait-for-scorer`
showed `waiting for scorer: ... Connection refused` every 2 seconds. The
Service name resolved, so the problem was not DNS. It had no pod behind it. A
missing Service would give a name lookup error instead.

**Fix.** `kubectl scale deployment radar-scorer --replicas=1`. The scorer was
ready about 7 seconds later, and the generator went `PodInitializing`, then
`Running`, then `1/1` on its own. The init log ended with `scorer is up`.
The autoscaler paused at zero replicas and read `22%/70%` again afterwards.

**Compare with entry 7.** There, a running generator kept sending into the
gap and lost 10 events. Here, a new generator never started sending, so
nothing was lost.

**Lesson.** `Init:0/1` is not an error. It means a startup dependency is not
met yet. The init container's own log, selected with `-c`, says which one.

## 9. ArgoCD app Degraded because the autoscaler had no metrics

**What I saw.** After ArgoCD deployed the radar app from Git, its health went
`Progressing` and then `Degraded`, while both pods were `1/1 Running`.

**How I found it.** `kubectl get hpa -n radar` showed `cpu: <unknown>/70%`.
`kubectl describe hpa radar-scorer -n radar` showed `ScalingActive False` with
`FailedGetResourceMetric ... the server could not find the requested resource
(get pods.metrics.k8s.io)`. The cluster had been rebuilt and had no
metrics-server. The pods were fine. One unhealthy object, the autoscaler,
was enough to mark the whole app Degraded.

**Fix.** Added `gitops/apps/metrics-server.yaml`, an ArgoCD Application that
installs the pinned chart (3.14.0) with the kind-only flag
`--kubelet-insecure-tls`. The root app found the new file by itself. Then
`metrics-server` went Healthy, and `radar` went Healthy a little later. The
HPA then read `cpu: 20%/70%`, the same as before.

**Lesson.** ArgoCD judges an app by all its objects, not only its pods. Also,
things installed by hand are lost when a cluster is rebuilt. Putting them in
Git is what makes a rebuild repeatable. The kind-only flag must not be used on
a real cluster.

## 10. A bad change that is Synced but not healthy, undone with Git

**What I did.** Changed the scorer image tag in `charts/radar/values.yaml` to
`9.9.9`, committed and pushed, and pressed Refresh in ArgoCD.

**What I saw.** The app went `OutOfSync` / `Healthy` (Git ahead of the
cluster), then `Synced` / `Progressing`, and stayed there for the minutes I
watched. It did not reach `Degraded` in that time. The new scorer pod was in
`ImagePullBackOff`, and the old scorer pod kept running the whole time.

**Meaning.** `Synced` only says the cluster matches Git. Git said 9.9.9, so
it matched. It says nothing about whether the app works. Health is the second
column.

**Fix.** Through Git only: `git revert --no-edit HEAD`, then `git push`, then
Refresh. The app went `OutOfSync`, `Synced`, `Healthy`. The original scorer
pod had never stopped, so nothing new had to start. The bad commit stays in
the history with the revert after it. I avoided `git reset`, which would
rewrite pushed history.

**Lesson.** With ArgoCD, a rollback is a Git commit. Fixing it with `kubectl`
would just be undone from Git.

## 11. Self-heal reverts a manual change

**What I did.** `kubectl scale deployment radar-generator -n radar
--replicas=3`, while Git says 1.

**What I saw.** Two new generator pods appeared in `Init:0/1` and were
`Terminating` within the same second. None reached `Running` in my output.
The Application went `Synced`, `OutOfSync`, then `Synced` again.
`spec.replicas` read `1` afterwards.

**Lesson.** With `selfHeal: true`, a hand change does not last. Compare the
Helm-only setup in entry 5, where a hand change stayed and then blocked the
next upgrade.

## 12. Small traps while setting up ArgoCD

- Running `kubectl` in the Windows Git Bash terminal instead of the dev
  container. It had no cluster settings, so it fell back to `localhost:8080`,
  which was the ArgoCD port-forward, and failed on its self-signed
  certificate. It never touched the cluster. Anything that talks to the
  cluster goes in the container terminal.
- A long command line was cut off right after `-f`, giving `flag needs an
  argument: 'f' in -f`. Saving the file first and putting `-f <file>` at the
  front of the command avoided it.
- The browser could not open the ArgoCD page until the port-forward showed
  `Handling connection for 8080`. `Forwarding from` only says the tunnel is
  open. `Handling connection` means a request actually came through.

## 13. The first image scan failed on real findings

**What I saw.** The first pull request with the Trivy scan went red on both
the scorer and the generator. The job built the image, and the scan step
exited with code 1.

**How I found it.** The end of the scan log had a table. It said `Total: 9
(HIGH: 9, CRITICAL: 0)`, all in the operating system layer of the base image
(Debian 13.8): glibc, OpenSSL and libzstd. Every row had status `fixed` and
a newer version listed. None of the findings were in the Python packages.

**What fixed it.** The fixes were already published but not yet in the
`python:3.12-slim` image we pulled. I added `apt-get update && apt-get
upgrade -y` (then cleaned the package lists) to both Dockerfiles. Both scans
went green on the next run.

**What I would do differently.** Pin the base image by hash and let a bot
propose updates, so the build does not depend on what Debian published that
day. Also note that a scan gate makes CI depend on upstream timing: a new
finding can turn a green pipeline red without any change from me.

## 14. Small traps while setting up CI

- Committed the scan change while still on an old, already merged branch.
  The commit had never been pushed, so nothing was lost: switching to a new
  branch and running `git cherry-pick <commit>` copied it across. Check
  `git branch --show-current` before `git commit`.
- Searching for how to run Trivy turned up a public supply-chain incident
  involving its GitHub Action. That changed the plan: actions are now pinned
  to full commit hashes. See `DECISIONS.md`.

## 15. First push to the container registry was denied

**What I saw.** The first run of the publish job on `main` failed on both
images. All the layers uploaded, then the registry answered `error from
registry: denied` and nothing more. The scorer job showed the same error
before it was cancelled because the generator had failed.

**How I found it.** I first suspected the package setup. The package pages
showed the opposite: both packages had been created, the source repository
was linked and verified, and the repo had the Admin role under Manage Actions
access. So the token and the label were fine. The two images were pushed at
the same time and share base layers, so I suspected the first-time creation
of the packages.

**What fixed it.** Re-running the failed jobs passed, now that the packages
existed. To avoid it happening again I added `max-parallel: 1`, so the two
images are pushed one after the other.

**What I would do differently.** I do not know the exact cause. The
timing theory fits the evidence but I did not prove it. If it comes back, I
would compare the first lines of the push log for both images.

## 16. A few failed sends every time the generator starts

**What I saw.** Right after each new generator pod started, its log showed
`send failed: Connection refused`: 2 lines in the first pod I checked, 4 in
the pod created by the end-to-end test. They were the first lines after the
startup message, less than a second of sends at 5 events per second.

**How I found it.** I counted them with `kubectl logs ... | grep -c "send
failed"`. The count stayed at 4 over the next few minutes, so it is a startup
blip and not a continuing problem.

**What fixed it.** Nothing yet. I do not know the cause. My first guess was a
gap while the scorer was being replaced, but the old scorer was still ready at
that moment, so the guess does not fit. The generator does not retry a failed
send, so each one is a lost event. For this demo that is acceptable.

**What I would do differently.** Look at it again in Phase 5, when the
generator's error counter and the scorer's metrics can show exactly when it
happens.


## 17. The monitoring app would not render

**What I saw.** After merging `gitops/apps/monitoring.yaml`, ArgoCD showed
the `monitoring` app with sync status `Unknown` and the namespace had no pods
at all. Nothing was broken in the cluster, because nothing had been installed.

**How I found it.** I read the problems ArgoCD attaches to the app with
`kubectl get application monitoring -n argocd -o jsonpath='{.status.conditions}'`.
The message came from Helm: the operator's TLS setting was on, but I had
turned off the admission webhook job that creates the certificate it needs.

**What fixed it.** One more setting, `prometheusOperator.tls.enabled: false`.
The chart refuses to render with one of the two on and the other off, and the
error message named both options.

**What I would do differently.** Render the chart on my own machine before
merging. I did that for the next change (`helm lint` and `helm template`) and
it is much faster than waiting for ArgoCD to tell me.

## 18. Grafana slow to start and restarting

**What I saw.** Grafana sat at `2/3` ready for more than 10 minutes after the
first sync and restarted 5 times. Later it went back to `2/3` for a while and
restarted a sixth time, while the app showed `Progressing`.

**How I found it.** `kubectl describe pod` showed the liveness and readiness
checks timing out. The Grafana log was full of `context deadline exceeded` and
`database is locked`, even for its own calls to itself. `kubectl top` showed
it using 275Mi of its 300Mi memory limit with almost no CPU, so it was waiting,
not working. Task Manager on the laptop showed memory at 93% (about 1 GB
free of 16 GB) and the disk at 100% in bursts.

**What fixed it.** I raised Grafana's memory limit to 512Mi and closed other
programs. The new pod had 0 restarts after its first few minutes. That is too
short to call it fixed, so I will check the restart count again later.

**What I would do differently.** Check the laptop's own RAM before sizing a
stack, not only the memory inside the Docker VM. The monitoring stack added
about 2.4 GiB to the node, more than my 1 to 2 GiB estimate. The likely cause
is the laptop running out of memory plus a tight limit, but I have not
proven which of the two mattered more.

## 19. The p99 latency was stuck at 0.099 seconds

**What I saw.** The first p99 graph for `radar_event_lag_seconds` read a flat
0.099, which looked like 99 milliseconds.

**How I found it.** The smallest bucket edge in the histogram was 0.1 seconds,
and 0.099 is exactly 0.99 times 0.1. When every event falls in the first
bucket, Prometheus spreads them evenly inside it, so the 99th percentile
comes out as 99% of the bucket's width. The number says "under 0.1 seconds"
and nothing more.

**What fixed it.** I added finer buckets (0.005, 0.01, 0.025 and 0.05 seconds)
to the scorer. After the new pod ran for a few minutes, p99 read about 0.009
to 0.014 seconds, so about 10 milliseconds. Even that sits just under a bucket
edge, so I describe it as "p99 under 25 ms", not as an exact figure.

**What I would do differently.** Choose bucket edges around the values I
expect before shipping a latency histogram, and treat any percentile that
equals a bucket edge times the quantile as a sign the buckets are too coarse.
