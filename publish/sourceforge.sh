#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./common.sh
source "${SCRIPT_DIR}/common.sh"

parse_publish_args "$@"

# --- CONFIGURATION ---
SF_USER="${SF_USER:-pproietti}"
SF_HOST="${SF_HOST:-frs.sourceforge.net}"
SF_BASE_DIR="${SF_BASE_DIR:-/home/frs/project/penguins-eggs/Packages}"

STAGE_DIR="$(mktemp -d "/tmp/sf_stage_XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

echo "---------------------------------------------------"
echo "📦 Staging universal packages from: ${EGGS_REPO_DIR}"
stage_universal_packages "$STAGE_DIR" "README.md"

if [[ -z "$(ls -A "$STAGE_DIR")" ]]; then
    echo "❌ Error: Staging directory is empty. Aborting sync." >&2
    exit 1
fi

echo "---------------------------------------------------"
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "🔍 Dry-run: previewing sync to ${SF_USER}@${SF_HOST}:${SF_BASE_DIR}/ ..."
else
    echo "🚀 Syncing universal packages to SourceForge (${SF_USER}@${SF_HOST}:${SF_BASE_DIR}/)..."
fi

rsync -avzP --delete "${RSYNC_EXTRA_ARGS[@]}" \
    "${STAGE_DIR}/" "${SF_USER}@${SF_HOST}:${SF_BASE_DIR}/"

echo "---------------------------------------------------"
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "✅ Dry-run completed (no remote changes made)."
else
    echo "✅ SourceForge mirror fully synchronized."
fi
