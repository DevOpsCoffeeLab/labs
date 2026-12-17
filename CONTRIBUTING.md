# Contributing to DevOpsCoffeeLab / Labs

This repo follows a simple but strict Git workflow, inspired by Git Flow and Conventional Commits. The goal: a readable history, and branches whose names say exactly what they do.

## Branches

- `develop` — always stable and usable. Never commit to it directly.
- One branch per feature, fix or piece of content, created from `develop`:

| Prefix | Usage | Example |
|---|---|---|
| `feat/` | New content (new lab, new section) | `feat/lab-02-helm-charts` |
| `fix/` | Bug fix (script, manifest, blocking typo) | `fix/verify-script-namespace-check` |
| `docs/` | Documentation only (README, comments) | `docs/update-prerequisites-lab01` |
| `chore/` | Maintenance (gitignore, CI, file reorganization) | `chore/update-gitignore` |
| `refactor/` | Rewrite without behavior change | `refactor/verify-script-lab01` |

**Rule**: the name after the `/` is in English, in kebab-case (words separated by hyphens), and always descriptive.

## Commits

Format: [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>
```

- **type**: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`
- **scope**: the part of the repo concerned (lab name, or `readme`, `gitignore`, etc.)
- **description**: **always in English**, imperative mood, lowercase, no trailing period

**Strict rule: commit messages are written in English.** This keeps the Git history consistent and readable by any tool or external contributor.

Examples:
```
feat(lab-02-helm): add starter manifest and verification script
fix(lab-01-pods): fix volume path in verify.sh
docs(readme): update available labs table
chore(gitignore): add terraform files
```

If a commit breaks compatibility or changes an established convention, add `!` after the type/scope and explain in the message body:
```
feat(lab-01-pods)!: rename lab namespace for consistency across labs
```

## Full workflow to add a new lab

```bash
# 1. Start from an up-to-date develop
git checkout develop
git pull origin develop

# 2. Create the feature branch
git checkout -b feat/lab-02-helm-charts

# 3. Work, committing in small coherent steps
git add lab-02-helm-charts/
git commit -m "feat(lab-02-helm): add readme and lab statement"
git commit -m "feat(lab-02-helm): add verification script"

# 4. Push the branch
git push -u origin feat/lab-02-helm-charts

# 5. Open a Pull Request to develop, review it yourself, then merge
```

## Pull Requests

- One PR = one lab or one coherent feature, not a catch-all
- The PR title follows the commit format (in English): `feat(lab-02-helm): add helm charts lab`
- Before merging, check that the lab's `verify.sh` script really works on a local cluster
- Squash-merge is recommended if the branch contains many small intermediate commits, to keep the `develop` history clean
