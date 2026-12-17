# DevOpsCoffeeLab — Labs

Hands-on labs to learn Kubernetes, Helm, ArgoCD and IaC by working on real clusters — not by ticking boxes in a quiz.

Each lab is self-contained: a problem statement, a starter manifest to complete, an automatic verification script, and a reference solution as a last resort.

## Available labs

| # | Lab | Topic | Level |
|---|-----|-------|-------|
| 01 | [Pods vs containers](./lab-01-pods-vs-containers) | Kubernetes — multi-container Pods | Beginner |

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

## A question, a bug, a lab idea?

Open an issue on this repo, or come and discuss it on [LinkedIn — DevOpsCoffeeLab](https://linkedin.com/company/devopscoffeelab).
