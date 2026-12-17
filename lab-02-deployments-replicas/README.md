# Lab 02 — A Deployment is not "a few copies of a Pod"

**DevOpsCoffeeLab** · Level: beginner · Estimated time: 30-45 min

[← Back to the lab list](../README.md)

## Context

You almost never create Pods by hand. You create a **Deployment**, which creates a **ReplicaSet**, whose only job is to keep N identical Pods running. Delete a Pod, and a new one appears. Change the image, and the Deployment creates a *new* ReplicaSet, scales it up while scaling the old one down, and keeps the old one around so you can roll back.

This lab makes you watch that chain of ownership with your own eyes: self-healing, rolling update, and rollback.

## Learning objectives

By the end of this lab, you will be able to explain and demonstrate:
- [ ] the ownership chain Deployment → ReplicaSet → Pods
- [ ] why a deleted Pod comes back on its own (and why a deleted ReplicaSet does too)
- [ ] how a rolling update creates a new ReplicaSet, and what `maxSurge` / `maxUnavailable` control
- [ ] how `kubectl rollout undo` works under the hood

## Prerequisites

- A working local Kubernetes cluster: [kind](https://kind.sigs.k8s.io/), [minikube](https://minikube.sigs.k8s.io/) or Docker Desktop with Kubernetes enabled
- `kubectl` installed and configured for that cluster
- A bash terminal (Linux, macOS, or WSL on Windows)
- Lab 01 done, or at least comfortable with what a Pod is

## Problem statement

Create a Deployment named `coffee-api` in the `devopscoffeelab-lab02` namespace with:

1. **3 replicas** of a container named **`api`** (image `nginx:1.27-alpine`, port 80)
2. A label selector `app: coffee-api` that matches the Pod template labels
3. A **RollingUpdate** strategy with `maxSurge: 1` and `maxUnavailable: 0` (never go below 3 ready Pods during an update)
4. A **readiness probe** (HTTP GET `/` on port 80), so Kubernetes knows when a new Pod can take traffic

Then you will break it, update it, and roll it back.

## Steps

### 1. Create the namespace

```bash
kubectl create namespace devopscoffeelab-lab02
```

### 2. Complete the manifest

Open `manifests/deployment.yaml` and fill in every `# TODO`.

### 3. Apply it and look at the ownership chain

```bash
kubectl apply -f manifests/deployment.yaml
kubectl get deploy,rs,pods -n devopscoffeelab-lab02 -l app=coffee-api
```

Notice the names: the ReplicaSet is named after the Deployment plus a hash, and each Pod is named after the ReplicaSet plus a random suffix. Check the owner of one Pod:

```bash
kubectl get pod -n devopscoffeelab-lab02 -l app=coffee-api \
  -o jsonpath='{.items[0].metadata.ownerReferences[0].kind}{"\n"}'
```

### 4. Self-healing

In a second terminal, watch the Pods:

```bash
kubectl get pods -n devopscoffeelab-lab02 -l app=coffee-api -w
```

Then delete one of them:

```bash
kubectl delete pod -n devopscoffeelab-lab02 <one-pod-name>
```

A replacement appears within seconds. Nobody "restarted" anything: the ReplicaSet saw 2 Pods instead of 3 and fixed the difference.

### 5. Rolling update

Change the image to `nginx:1.27.3-alpine`:

```bash
kubectl set image deployment/coffee-api api=nginx:1.27.3-alpine -n devopscoffeelab-lab02
kubectl rollout status deployment/coffee-api -n devopscoffeelab-lab02
kubectl get rs -n devopscoffeelab-lab02 -l app=coffee-api
```

You now have **two** ReplicaSets: the new one with 3 Pods, the old one scaled to 0. The old one is not garbage: it is your rollback.

### 6. Rollback

```bash
kubectl rollout history deployment/coffee-api -n devopscoffeelab-lab02
kubectl rollout undo deployment/coffee-api -n devopscoffeelab-lab02
kubectl get rs -n devopscoffeelab-lab02 -l app=coffee-api
```

The rollback did not rebuild anything: it scaled the old ReplicaSet back up and the new one down.

### 7. Run the verification script

```bash
chmod +x verify/verify.sh
./verify/verify.sh
```

The script checks the Deployment spec, deletes a Pod to test self-healing, and checks that a rollout created more than one ReplicaSet.

## Going further

- Set `maxUnavailable: 1` and `maxSurge: 0`, then update again. What changes in the watch output?
- Use an image tag that does not exist (`nginx:does-not-exist`). Why do your 3 old Pods keep serving? (Hint: `maxUnavailable: 0` plus the readiness probe.)

## If you are stuck

A complete solution file is available in `solution/deployment-solution.yaml` — but make a serious attempt before taking a look.

## Cleanup

```bash
kubectl delete namespace devopscoffeelab-lab02
```

---

A blocker, a question, a suggestion for improvement? Open an issue on this repo or come and discuss it on [LinkedIn — DevOpsCoffeeLab](https://linkedin.com/company/devopscoffeelab).
