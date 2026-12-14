#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./common.sh
source "${SCRIPT_DIR}/common.sh"

parse_publish_args "$@"

# --- CONFIGURATION ---
BASKET_USER="${BASKET_USER:-artisan}"
BASKET_HOST="${BASKET_HOST:-penguins-eggs.net}"
BASKET_DEST_DIR="${BASKET_DEST_DIR:-/home/artisan/basket/packages}"

STAGE_DIR="$(mktemp -d "/tmp/basket_stage_XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

echo "---------------------------------------------------"
echo "📦 Staging universal packages from: ${EGGS_REPO_DIR}"
stage_universal_packages "$STAGE_DIR" "README.html"

if [[ -z "$(ls -A "$STAGE_DIR")" ]]; then
    echo "❌ Error: Staging directory is empty. Aborting sync." >&2
    exit 1
fi

echo "---------------------------------------------------"
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "🔍 Dry-run: previewing sync to ${BASKET_USER}@${BASKET_HOST}:${BASKET_DEST_DIR}/ ..."
else
    echo "🚀 Syncing universal packages to ${BASKET_USER}@${BASKET_HOST}:${BASKET_DEST_DIR}/ ..."
fi

rsync -avzP --delete "${RSYNC_EXTRA_ARGS[@]}" \
    "${STAGE_DIR}/" "${BASKET_USER}@${BASKET_HOST}:${BASKET_DEST_DIR}/"

echo "---------------------------------------------------"
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "✅ Dry-run completed (no remote changes made)."
else
    echo "✅ Basket mirror fully synchronized at https://penguins-eggs.net/basket/packages/"
fi
