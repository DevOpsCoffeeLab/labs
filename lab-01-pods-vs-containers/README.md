# Lab 01 — Why a Pod is not a container

**DevOpsCoffeeLab** · Level: beginner · Estimated time: 30-45 min

[← Back to the lab list](../README.md)

## Context

A Pod can hold several containers that share the same network and the same ephemeral storage. That is what makes the *sidecar* pattern possible: a main container does the work, a second one assists it (logs, proxy, file synchronization...) without ever communicating over the external network.

This lab has you build that pattern with your own hands, so it stops being a sentence in the documentation and becomes something you have seen work.

## Learning objectives

By the end of this lab, you will be able to explain and demonstrate:
- [ ] why two containers in the same Pod can share a file without any API or network
- [ ] how to declare an `emptyDir` volume and mount it in several containers
- [ ] how to inspect and debug a multi-container Pod with `kubectl exec` and `kubectl logs -c`

## Prerequisites

- A working local Kubernetes cluster: [kind](https://kind.sigs.k8s.io/), [minikube](https://minikube.sigs.k8s.io/) or Docker Desktop with Kubernetes enabled
- `kubectl` installed and configured for that cluster
- A bash terminal (Linux, macOS, or WSL on Windows)

Check that your cluster responds before you start:
```bash
kubectl cluster-info
```

## Problem statement

Create a Pod named `web-with-logger` in the `devopscoffeelab-lab01` namespace, containing:

1. A **`web`** container (image `nginx:1.27-alpine`) that serves a web page
2. A **`logger`** container (image `busybox:1.36`) that writes a timestamped line to `/var/log/shared/access.log` every 5 seconds
3. An `emptyDir` volume named `shared-logs`, mounted on `/var/log/shared` in **both** containers

The goal: prove that the `web` container can read a file written by the `logger` container, with no network or API between them — only the Pod's shared volume.

## Steps

### 1. Create the namespace

```bash
kubectl create namespace devopscoffeelab-lab01
```

### 2. Complete the manifest

Open `manifests/pod.yaml`. The `web` container is already configured. What remains is to complete the `logger` container's command (look for the `# TODO` markers) so that it writes a line to the log file every 5 seconds.

Hint: a shell `while true; do ... ; sleep 5; done` loop does the job nicely.

### 3. Apply the manifest

```bash
kubectl apply -f manifests/pod.yaml
```

### 4. Verify manually (optional but recommended)

```bash
kubectl get pod web-with-logger -n devopscoffeelab-lab01
kubectl exec -n devopscoffeelab-lab01 web-with-logger -c web -- cat /var/log/shared/access.log
```

If you see log lines appearing on the `web` side even though they are written by `logger`, you have understood the essence of the lab.

### 5. Run the verification script

```bash
chmod +x verify/verify.sh
./verify/verify.sh
```

The script automatically replays the checks above and gives you a clear report.

## If you are stuck

A complete solution file is available in `solution/pod-solution.yaml` — but make a serious attempt before taking a look. The goal is not to have a running Pod, it is to understand why it runs.

## Cleanup

```bash
kubectl delete namespace devopscoffeelab-lab01
```

---

A blocker, a question, a suggestion for improvement? Open an issue on this repo or come and discuss it on [LinkedIn — DevOpsCoffeeLab](https://linkedin.com/company/devopscoffeelab).
