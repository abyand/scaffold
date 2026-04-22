# Scaffold Project Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a minimal reusable project scaffold with tracked versioning, automated GitHub Actions version bumping on PR merge, and a self-deleting init script.

**Architecture:** A flat, file-based scaffold — no build system, no runtime dependencies. The `.constants` file is the single source of truth for `VERSION`. The GitHub Actions workflow reads and writes `.constants` directly using bash. `init.sh` strips scaffold artifacts and removes itself on first run.

**Tech Stack:** Bash, GitHub Actions (YAML), dotenv-style key-value files.

---

## File Map

| File | Action | Responsibility |
|------|--------|---------------|
| `.constants` | Create | Tracked project constants; starts with `VERSION=1.0.0` |
| `.env.example` | Create | Template for local secrets/env vars |
| `.gitignore` | Create | Ignores `.env`, `scratch/*` (not `.gitkeep`) |
| `scratch/.gitkeep` | Create | Tracks the scratch folder without tracking its contents |
| `INSTRUCTIONS.md` | Create | Developer guide for PR prefix convention and scaffold usage |
| `init.sh` | Create | Bootstrap script: removes `.git/`, prints reminder, deletes itself |
| `.github/workflows/version-bump.yml` | Create | CI: validates PR title, bumps version, commits back to main |

---

### Task 1: Scaffold base files

**Files:**
- Create: `.constants`
- Create: `.env.example`
- Create: `.gitignore`
- Create: `scratch/.gitkeep`

- [ ] **Step 1: Create `.constants`**

```sh
VERSION=1.0.0
```

Save to `.constants` at repo root.

- [ ] **Step 2: Create `.env.example`**

```sh
# Copy this file to .env and fill in your values
# Do NOT commit .env

# Example:
# DATABASE_URL=postgres://localhost:5432/mydb
# SECRET_KEY=changeme
```

Save to `.env.example` at repo root.

- [ ] **Step 3: Create `.gitignore`**

```gitignore
# Local environment secrets
.env

# Scratch folder contents (folder itself is tracked via .gitkeep)
scratch/*
!scratch/.gitkeep
```

Save to `.gitignore` at repo root.

- [ ] **Step 4: Create `scratch/.gitkeep`**

Create an empty file at `scratch/.gitkeep`.

- [ ] **Step 5: Commit**

```bash
git add .constants .env.example .gitignore scratch/.gitkeep
git commit -m "chore: add base scaffold files"
```

---

### Task 2: Write `INSTRUCTIONS.md`

**Files:**
- Create: `INSTRUCTIONS.md`

- [ ] **Step 1: Create `INSTRUCTIONS.md`**

```markdown
# Scaffold Instructions

## PR Title Convention

All pull requests to `main` **must** use one of the following title prefixes.
The CI job will reject PRs that don't match.

| Prefix       | Effect on version         | When to use                          |
|--------------|---------------------------|--------------------------------------|
| `breaking:`  | Major bump (`1.x.x → 2.0.0`) | Incompatible API or behavior change |
| `feat:`      | Minor bump (`1.2.x → 1.3.0`) | New feature, backwards compatible   |
| `fix:`       | Patch bump (`1.2.3 → 1.2.4`) | Bug fix                             |
| `chore:`     | Patch bump (`1.2.3 → 1.2.4`) | Maintenance, deps, config           |
| `test:`      | No bump                   | Tests only, no shipped code changed  |

## How Version Bumping Works

When a PR is merged into `main`, the GitHub Actions workflow:
1. Reads `VERSION` from `.constants`
2. Applies the bump rule based on the PR title prefix
3. Writes the new version back to `.constants`
4. Commits the change directly to `main` with `[skip ci]` to avoid loops

## `.constants` File

`.constants` is a shell-sourceable `KEY=VALUE` file tracked in git.
It starts with `VERSION=1.0.0`. You can append project-specific constants:

```sh
VERSION=1.0.0
APP_NAME=myapp
DEFAULT_REGION=us-east-1
```

Source it in scripts with:
```sh
source .constants
echo $VERSION
```

## `scratch/` Folder

The `scratch/` folder is for local research, experiments, and notes only.
Its contents are gitignored — nothing inside it will ever be committed.
Use it freely without worrying about polluting the repo.

## Starting a New Project from This Scaffold

1. Clone or copy this scaffold into a new directory
2. Run `./init.sh` — this will:
   - Delete the `.git/` folder (clears scaffold history)
   - Print a reminder to initialise a new git repo
   - Delete itself
3. Run `git init` and set up your new remote
4. Start building
```

- [ ] **Step 2: Commit**

```bash
git add INSTRUCTIONS.md
git commit -m "docs: add scaffold instructions"
```

---

### Task 3: Write `init.sh`

**Files:**
- Create: `init.sh`

- [ ] **Step 1: Create `init.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Initialising new project from scaffold..."

# Remove scaffold git history
if [ -d ".git" ]; then
  rm -rf .git
  echo "✓ Removed .git — scaffold history cleared."
else
  echo "⚠ No .git folder found, skipping."
fi

echo ""
echo "Next steps:"
echo "  git init"
echo "  git remote add origin <your-repo-url>"
echo "  git add ."
echo "  git commit -m \"chore: initial commit\""
echo ""
echo "Done. This script will now delete itself."

# Self-delete
rm -- "$0"
```

- [ ] **Step 2: Make it executable**

```bash
chmod +x init.sh
```

- [ ] **Step 3: Verify the script runs correctly in a temp directory**

```bash
# Copy scaffold to a temp location and run init.sh
cp -r . /tmp/scaffold-test
cd /tmp/scaffold-test
./init.sh
# Expected output:
# Initialising new project from scaffold...
# ✓ Removed .git — scaffold history cleared.
#
# Next steps:
#   git init
#   ...
# Done. This script will now delete itself.

# Verify .git is gone
ls -la /tmp/scaffold-test | grep -v ".git" && echo "✓ .git removed"

# Verify init.sh deleted itself
[ ! -f /tmp/scaffold-test/init.sh ] && echo "✓ init.sh deleted itself"

# Clean up
rm -rf /tmp/scaffold-test
cd -
```

- [ ] **Step 4: Commit**

```bash
git add init.sh
git commit -m "chore: add init script"
```

---

### Task 4: Write GitHub Actions version bump workflow

**Files:**
- Create: `.github/workflows/version-bump.yml`

- [ ] **Step 1: Create the workflow directory**

```bash
mkdir -p .github/workflows
```

- [ ] **Step 2: Create `.github/workflows/version-bump.yml`**

```yaml
name: Version Bump

on:
  pull_request:
    types: [closed]
    branches:
      - main

permissions:
  contents: write

jobs:
  bump-version:
    if: github.event.pull_request.merged == true
    runs-on: ubuntu-latest

    steps:
      - name: Checkout main
        uses: actions/checkout@v4
        with:
          ref: main
          fetch-depth: 0
          token: ${{ secrets.GITHUB_TOKEN }}

      - name: Validate and determine bump type
        id: bump
        run: |
          PR_TITLE="${{ github.event.pull_request.title }}"
          echo "PR title: $PR_TITLE"

          if [[ "$PR_TITLE" == breaking:* ]]; then
            echo "type=major" >> $GITHUB_OUTPUT
          elif [[ "$PR_TITLE" == feat:* ]]; then
            echo "type=minor" >> $GITHUB_OUTPUT
          elif [[ "$PR_TITLE" == fix:* ]]; then
            echo "type=patch" >> $GITHUB_OUTPUT
          elif [[ "$PR_TITLE" == chore:* ]]; then
            echo "type=patch" >> $GITHUB_OUTPUT
          elif [[ "$PR_TITLE" == test:* ]]; then
            echo "type=none" >> $GITHUB_OUTPUT
          else
            echo "❌ PR title does not match required prefix."
            echo "   Allowed prefixes: breaking:, feat:, fix:, chore:, test:"
            echo "   Got: $PR_TITLE"
            exit 1
          fi

      - name: Bump version in .constants
        if: steps.bump.outputs.type != 'none'
        run: |
          BUMP_TYPE="${{ steps.bump.outputs.type }}"

          # Read current version
          CURRENT=$(grep '^VERSION=' .constants | cut -d'=' -f2)
          echo "Current version: $CURRENT"

          MAJOR=$(echo "$CURRENT" | cut -d'.' -f1)
          MINOR=$(echo "$CURRENT" | cut -d'.' -f2)
          PATCH=$(echo "$CURRENT" | cut -d'.' -f3)

          # Apply bump rule
          if [ "$BUMP_TYPE" = "major" ]; then
            MAJOR=$((MAJOR + 1))
            MINOR=0
            PATCH=0
          elif [ "$BUMP_TYPE" = "minor" ]; then
            MINOR=$((MINOR + 1))
            PATCH=0
          elif [ "$BUMP_TYPE" = "patch" ]; then
            PATCH=$((PATCH + 1))
          fi

          NEW_VERSION="$MAJOR.$MINOR.$PATCH"
          echo "New version: $NEW_VERSION"

          # Write back to .constants (replace only the VERSION line)
          sed -i "s/^VERSION=.*/VERSION=$NEW_VERSION/" .constants

          echo "new_version=$NEW_VERSION" >> $GITHUB_OUTPUT
        id: version

      - name: Commit and push version bump
        if: steps.bump.outputs.type != 'none'
        run: |
          git config user.name "github-actions[bot]"
          git config user.email "github-actions[bot]@users.noreply.github.com"
          git add .constants
          git commit -m "chore: bump version to ${{ steps.version.outputs.new_version }} [skip ci]"
          git push origin main
```

- [ ] **Step 3: Commit**

```bash
git add .github/workflows/version-bump.yml
git commit -m "ci: add version bump workflow"
```

---

### Task 5: End-to-end verification

- [ ] **Step 1: Verify all expected files exist**

```bash
# Run from repo root
for f in .constants .env.example .gitignore scratch/.gitkeep INSTRUCTIONS.md init.sh .github/workflows/version-bump.yml; do
  [ -f "$f" ] && echo "✓ $f" || echo "✗ MISSING: $f"
done
```

Expected: all seven lines print with `✓`.

- [ ] **Step 2: Verify `.constants` initial content**

```bash
cat .constants
# Expected output:
# VERSION=1.0.0
```

- [ ] **Step 3: Verify `.gitignore` correctness**

```bash
# .env should be ignored
echo "TEST=1" > .env
git check-ignore -v .env
# Expected: .gitignore:2:.env    .env

# scratch contents should be ignored
echo "notes" > scratch/notes.txt
git check-ignore -v scratch/notes.txt
# Expected: .gitignore:5:scratch/*   scratch/notes.txt

# scratch/.gitkeep should NOT be ignored
git check-ignore -v scratch/.gitkeep || echo "✓ scratch/.gitkeep is NOT ignored"

# Clean up test files
rm .env scratch/notes.txt
```

- [ ] **Step 4: Verify `init.sh` is executable**

```bash
[ -x init.sh ] && echo "✓ init.sh is executable" || echo "✗ init.sh is not executable"
```

- [ ] **Step 5: Verify workflow YAML is valid**

```bash
# Check for syntax errors using python (available on most systems)
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/version-bump.yml'))" && echo "✓ YAML is valid"
```

- [ ] **Step 6: Final commit if any loose changes**

```bash
git status
# Should show clean working tree. If not:
git add -A
git commit -m "chore: finalize scaffold"
```
