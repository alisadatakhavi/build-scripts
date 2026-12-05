#!/usr/bin/env bash
#
# bootstrap.sh — tiny loader you keep locally (or run via curl).
# Pulls the latest ubuntu-server-setup.sh from GitHub and runs it,
# so the interactive menu gets a real terminal instead of a pipe.
#
set -euo pipefail

REPO="alisadatakhavi/build-scripts"
BRANCH="main"
SCRIPT="ubuntu-server-setup.sh"

# The branch URL on raw.githubusercontent.com is cached for several minutes, so
# ask the API for the newest commit and download that exact version
REF="$(curl -fsS --max-time 10 -H 'Accept: application/vnd.github.sha' \
    "https://api.github.com/repos/${REPO}/commits/${BRANCH}" 2>/dev/null || true)"
if [[ ! "$REF" =~ ^[0-9a-f]{40}$ ]]; then
    echo "WARNING: could not look up the latest commit; the download may be a few minutes old." >&2
    REF="$BRANCH"
fi
URL="https://raw.githubusercontent.com/${REPO}/${REF}/${SCRIPT}"

TMP="$(mktemp /tmp/${SCRIPT}.XXXXXX)"
cleanup() { rm -f "$TMP"; }
trap cleanup EXIT

echo "Fetching latest ${SCRIPT} from ${REPO}@${REF:0:7}..."
curl -fsSL "$URL" -o "$TMP"
chmod +x "$TMP"

exec sudo bash "$TMP"
