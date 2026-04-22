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
