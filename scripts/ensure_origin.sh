#!/usr/bin/env bash
# Restore the GitHub origin remote if a tool emptied .git/config.
#
# The address is this checkout's own and is not kept in the repository: it is
# ATELIER_ORIGIN_URL when that is set, else the first line of
# scripts/github-origin.url (git-ignored; see github-origin.url.example).
# With neither, there is nothing to restore and nothing is changed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
URL="${ATELIER_ORIGIN_URL:-}"
if [ -z "$URL" ] && [ -f "$ROOT/scripts/github-origin.url" ]; then
  URL="$(tr -d '[:space:]' < "$ROOT/scripts/github-origin.url")"
fi
if [ -z "$URL" ]; then
  exit 0
fi
cd "$ROOT"
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi
current="$(git remote get-url origin 2>/dev/null || true)"
if [ -z "$current" ]; then
  git remote add origin "$URL"
  exit 0
fi
if [ "$current" != "$URL" ]; then
  git remote set-url origin "$URL"
fi
