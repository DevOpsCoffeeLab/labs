# DevOpsCoffeeLab — Labs ☕

[![LinkedIn](https://img.shields.io/badge/LinkedIn-DevOpsCoffeeLab-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/company/devopscoffeelab)
![Labs](https://img.shields.io/badge/labs-2-brightgreen)
![Level](https://img.shields.io/badge/level-beginner%20%E2%86%92%20intermediate-blue)

> Learn Kubernetes and Helm, one coffee at a time.

Hands-on labs to learn Kubernetes, Helm, ArgoCD and IaC by working on real clusters — not by ticking boxes in a quiz.

Each lab is self-contained: a problem statement, a starter manifest to complete, an automatic verification script, and a reference solution as a last resort.

## Who is it for?

- Developers and ops people who have read the Kubernetes docs but never *felt* how things work
- Junior DevOps / Platform engineers preparing for real-world work or the CKA/CKAD
- Anyone who prefers breaking a local cluster to memorizing definitions

Everything runs on a **local cluster** (kind, minikube or Docker Desktop): no cloud account, no credit card.

## Quick start

```bash
git clone https://github.com/devopscoffeelab/labs.git
cd labs
kind create cluster --name coffeelab   # or use minikube / Docker Desktop
cd lab-01-pods-vs-containers && cat README.md
```

## Available labs

| # | Lab | Topic | Level |
|---|-----|-------|-------|
| 01 | [Pods vs containers](./lab-01-pods-vs-containers) | Kubernetes — multi-container Pods | Beginner |
| 02 | [Deployments and ReplicaSets](./lab-02-deployments-replicas) | Kubernetes — self-healing, rolling update, rollback | Beginner |

*(this table grows with every new lab published)*

## How to use a lab

1. Go to the folder of the lab you are interested in
2. Read its `README.md` — each lab has its own context, objectives and prerequisites
3. Complete the files marked `# TODO`
4. Run the lab's `verify/verify.sh` script to validate your work automatically
5. If you are stuck, the reference solution is in the `solution/` folder — but make a serious attempt first

## Structure convention

Every lab follows the same layout:

```
lab-XX-lab-name/
├── README.md              # context, objectives, steps
├── manifests/             # starter files with TODOs
├── verify/
│   └── verify.sh          # automatic verification script
└── solution/              # reference solution
```

## General prerequisites

- `kubectl` configured against a local cluster ([kind](https://kind.sigs.k8s.io/), [minikube](https://minikube.sigs.k8s.io/), or Docker Desktop)
- For the upcoming Helm/ArgoCD labs: `helm` and/or the `argocd` CLI installed (specified lab by lab)

## Contributing / development workflow

This repo follows a strict branch and commit convention. See [CONTRIBUTING.md](./CONTRIBUTING.md) for the full details.

## Roadmap

Upcoming topics (order may change): readiness and liveness probes, ConfigMaps and Secrets, Services and networking, Helm charts, GitOps with ArgoCD, Terraform basics.

Want a specific topic? Open an issue with the `lab-idea` label.

## A question, a bug, a lab idea?

Open an issue on this repo, or come and discuss it on [LinkedIn — DevOpsCoffeeLab](https://linkedin.com/company/devopscoffeelab).
