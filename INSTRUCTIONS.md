# Scaffold Instructions

## PR Title Convention

All pull requests to `main` **must** use one of the following title prefixes.
The CI job will reject PRs that don't match.

| Prefix       | Effect on version             | When to use                           |
|--------------|-------------------------------|---------------------------------------|
| `breaking:`  | Major bump (`1.x.x → 2.0.0`) | Incompatible API or behavior change   |
| `feat:`      | Minor bump (`1.2.x → 1.3.0`) | New feature, backwards compatible     |
| `fix:`       | Patch bump (`1.2.3 → 1.2.4`) | Bug fix                               |
| `chore:`     | Patch bump (`1.2.3 → 1.2.4`) | Maintenance, deps, config             |
| `test:`      | No bump                       | Tests only, no shipped code changed   |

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
