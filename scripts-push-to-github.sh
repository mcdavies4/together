#!/usr/bin/env bash
set -euo pipefail
if ! command -v git >/dev/null 2>&1; then echo "Git is required. Install Xcode Command Line Tools: xcode-select --install"; exit 1; fi
if [ ! -f package.json ]; then echo "Run this script from the Together project folder."; exit 1; fi
read -r -p "Paste the empty GitHub repository URL (e.g. https://github.com/yourname/together.git): " REPO_URL
if [[ ! "$REPO_URL" =~ ^https://github.com/[^/]+/[^/]+(\.git)?$ ]]; then echo "Please enter a GitHub HTTPS repository URL."; exit 1; fi
if [ ! -d .git ]; then git init; fi
git add .
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then git commit -m "Build Together v1.0 foundation"; else git commit -m "Update Together v1.0" || true; fi
git branch -M main
if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$REPO_URL"; else git remote add origin "$REPO_URL"; fi
git push -u origin main
echo "Together pushed successfully: $REPO_URL"
