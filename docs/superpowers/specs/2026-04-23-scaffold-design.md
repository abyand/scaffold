# Scaffold Project Design

**Date:** 2026-04-23  
**Status:** Approved

## Overview

A minimal, reusable project scaffold that provides:
- A tracked constants file (`.constants`) with semantic versioning
- Automated version bumping via GitHub Actions on PR merge
- A self-deleting init script to bootstrap new projects from the scaffold

---

## Project Structure

```
scaffold/
├── .constants               # Tracked constants; starts with VERSION=1.0.0
├── .env.example             # Template for secrets/local env vars (not tracked at .env)
├── .gitignore               # Ignores .env, scratch/
├── INSTRUCTIONS.md          # Developer guide for the commit/PR workflow
├── init.sh                  # One-time bootstrap script; deletes itself when done
└── .github/
    └── workflows/
        └── version-bump.yml # CI: validates PR title, bumps VERSION on merge to main
```

---

## `.constants` File

Tracked in git. Source of truth for `VERSION` and any future project-level constants. Projects extending this scaffold may append their own `KEY=VALUE` entries.

Initial content:
```sh
VERSION=1.0.0
```

Shell-sourceable (`source .constants`) and compatible with standard dotenv tooling.

---

## `.env.example`

Standard dotenv template for secrets and local configuration. `.env` is gitignored; `.env.example` is tracked as a reference. Not used for versioning.

---

## `.gitignore`

Ignores at minimum:
- `.env`
- `scratch/`

---

## `scratch/` Directory

A local-only folder for research, experiments, and notes. Pre-created in the scaffold with a `scratch/.gitkeep` file so the folder is tracked in git. `.gitignore` ignores `scratch/*` but not `scratch/.gitkeep`, so the folder structure is preserved while its contents remain local-only.

---

## Versioning Rules

Bump is determined by the merged PR title prefix:

| Prefix      | Bump   | Example             |
|-------------|--------|---------------------|
| `breaking:` | major  | `1.2.3` → `2.0.0`  |
| `feat:`     | minor  | `1.2.3` → `1.3.0`  |
| `fix:`      | patch  | `1.2.3` → `1.2.4`  |
| `chore:`    | patch  | `1.2.3` → `1.2.4`  |
| `test:`     | none   | `1.2.3` → `1.2.3`  |

- `breaking:` resets minor and patch to 0
- `feat:` resets patch to 0
- PRs with a title that does not match any prefix cause the CI job to fail with a clear error message

---

## GitHub Actions Workflow

**File:** `.github/workflows/version-bump.yml`  
**Trigger:** `pull_request` closed event on `main`, filtered to `merged == true`  
**Permission required:** `contents: write`

Steps:
1. Validate PR title prefix — fail with descriptive error if unrecognized
2. Read `VERSION` from `.constants`
3. Split into `MAJOR`, `MINOR`, `PATCH`
4. Apply bump rule
5. Write `VERSION=x.y.z` back to `.constants`
6. Commit and push to `main` with message: `chore: bump version to x.y.z [skip ci]`

The `[skip ci]` tag prevents the version bump commit from re-triggering the workflow.

---

## `INSTRUCTIONS.md`

Documents the developer workflow:
- Allowed PR title prefixes and their effect on the version
- Purpose of the `scratch/` folder
- How to use `init.sh` to bootstrap a new project
- How to extend `.constants` with project-specific constants

---

## `init.sh`

One-time script run by a developer when starting a new project from this scaffold.

Steps:
1. Delete `.git/` to wipe scaffold git history
2. Print reminder to run `git init` and configure a new remote
3. Delete itself (`rm -- "$0"`)

Minimal by design. The developer takes over after running it.
