#!/bin/bash
set -euo pipefail

URL_BASE="${FRESH_EGGS_URL_BASE:-https://penguins-eggs.net/basket/packages}"
URL_BASE="${URL_BASE%/}"

usage() {
    cat <<EOF
Usage: $0 [options]

Universal bootstrap installer for Penguins' Eggs (eggs, chef, wizard).
Downloads the latest static eggs-setup binary for this CPU architecture
from ${URL_BASE}/ and runs it.

Options:
  --usr-bin          Install binaries directly into /usr/bin (recommended when
                     /usr/local/bin is excluded from sudo's secure_path)
  --prefix <dir>     Install binaries into a custom target directory
                     (default: /usr/local/bin, with fallback to /usr/bin)
  --uninstall        Remove eggs, chef, wizard, and shell completions
  -v, --version      Download and print the latest eggs-setup version info
  -h, --help         Display this help message and exit
EOF
}

title() {
    if [[ -t 1 && -n "${TERM:-}" ]]; then clear || true; fi
    echo "=========================================================="
    echo " UNIVERSAL INSTALLER FOR PENGUINS' EGGS (eggs-setup)"
    echo "=========================================================="
    echo ""
}

SETUP_ARGS=()
SHOW_VERSION_ONLY=0
IS_UNINSTALL=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help|help)
            usage
            exit 0
            ;;
        --cli)
            # Accepted as a backwards-compatible alias for default installation
            shift
            ;;
        --usr-bin)
            SETUP_ARGS+=("--usr-bin")
            shift
            ;;
        --uninstall)
            SETUP_ARGS+=("--uninstall")
            IS_UNINSTALL=1
            shift
            ;;
        --prefix)
            if [[ $# -lt 2 || -z "${2:-}" ]]; then
                echo "❌ Error: --prefix requires a target directory argument." >&2
                usage >&2
                exit 1
            fi
            SETUP_ARGS+=("--prefix" "$2")
            shift 2
            ;;
        --prefix=*)
            if [[ -z "${1#--prefix=}" ]]; then
                echo "❌ Error: --prefix requires a non-empty target directory." >&2
                usage >&2
                exit 1
            fi
            SETUP_ARGS+=("$1")
            shift
            ;;
        -v|--version|version)
            SETUP_ARGS+=("--version")
            SHOW_VERSION_ONLY=1
            shift
            ;;
        --gui|--chef|--tailor|--legacy)
            echo "❌ Error: '$1' is no longer supported." >&2
            echo "   A single universal package now installs eggs, chef, and wizard (TUI)." >&2
            echo "   Run '$0' without '$1' to install the full suite." >&2
            exit 1
            ;;
        *)
            echo "❌ Error: Unsupported option '$1'." >&2
            usage >&2
            exit 1
            ;;
    esac
done

NEED_ROOT=1
if [[ "$SHOW_VERSION_ONLY" -eq 1 && "${#SETUP_ARGS[@]}" -eq 1 ]]; then
    NEED_ROOT=0
fi

# --- OS and architecture detection ---
OS_NAME="$(uname -s)"
if [[ "$OS_NAME" != "Linux" ]]; then
    echo "❌ Error: Unsupported operating system '$OS_NAME' (Linux is required)." >&2
    exit 1
fi

ARCH="$(uname -m)"
case "$ARCH" in
    x86_64|amd64)   PKG_ARCH="amd64" ;;
    aarch64|arm64)  PKG_ARCH="arm64" ;;
    riscv64)        PKG_ARCH="riscv64" ;;
    *)
        echo "❌ Error: Unsupported architecture '$ARCH'." >&2
        echo "   Universal installers are available for: x86_64 (amd64), aarch64 (arm64), riscv64." >&2
        exit 1
        ;;
esac

# --- Privilege and dependency checks ---
if [[ "$NEED_ROOT" -eq 1 && "$EUID" -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
        echo "❌ Error: Root privileges are required and 'sudo' is unavailable. Run as root." >&2
        exit 1
    fi
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "❌ Error: 'curl' is required to download the universal installer. Install it and try again." >&2
    exit 1
fi

PRETTY_NAME="Linux"
if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    PRETTY_NAME="${PRETTY_NAME:-${NAME:-Linux}}"
fi

title
echo "Detected system: $PRETTY_NAME"
echo "Architecture:    $ARCH ($PKG_ARCH)"
echo ""

# ==============================================================================
# --- Search and download ---
# ==============================================================================

FETCH_URL="${URL_BASE}/"
echo "🔍 Looking for the latest universal installer at: $FETCH_URL"

INDEX="$(curl --fail --silent --show-error --location "$FETCH_URL")"

HREF_PATTERN="href=[\"']([^\"'?#]*/)?eggs-setup-[0-9][a-zA-Z0-9._-]*-${PKG_ARCH}[\"']"
LATEST_PKG="$(printf '%s\n' "$INDEX" \
    | grep -oE "$HREF_PATTERN" \
    | sed -E "s/^href=[\"']([^\"']*\/)?//; s/[\"']$//" \
    | sort -u \
    | sort -V \
    | tail -n 1 || true)"

if [[ -z "$LATEST_PKG" ]]; then
    PLAIN_PATTERN="eggs-setup-[0-9][a-zA-Z0-9._-]*-${PKG_ARCH}"
    LATEST_PKG="$(printf '%s\n' "$INDEX" \
        | grep -oE "$PLAIN_PATTERN" \
        | sort -u \
        | sort -V \
        | tail -n 1 || true)"
fi

if [[ -z "$LATEST_PKG" ]]; then
    echo "❌ Error: No compatible universal installer found for $ARCH ($PKG_ARCH) at $FETCH_URL" >&2
    exit 1
fi

DOWNLOAD_URL="${FETCH_URL}${LATEST_PKG}"
DOWNLOAD_DIR="$(mktemp -d)"
chmod 0755 "$DOWNLOAD_DIR"
trap 'rm -rf "$DOWNLOAD_DIR"' EXIT
LOCAL_FILE="${DOWNLOAD_DIR}/${LATEST_PKG}"

echo "✅ Found: $LATEST_PKG"
echo "⬇️  Downloading..."

if ! curl --fail --location -o "$LOCAL_FILE" "$DOWNLOAD_URL"; then
    echo "❌ Error: Failed to download $DOWNLOAD_URL" >&2
    exit 1
fi

if [[ ! -s "$LOCAL_FILE" ]]; then
    echo "❌ Error: Downloaded installer is empty." >&2
    exit 1
fi

chmod 0755 "$LOCAL_FILE"
echo "✅ Download complete: $LOCAL_FILE"

# Preflight verification (runs without root)
if ! VERSION_INFO="$("$LOCAL_FILE" --version 2>&1)"; then
    echo "❌ Error: Failed to execute downloaded installer ($LOCAL_FILE)." >&2
    echo "   $VERSION_INFO" >&2
    echo "   Hint: if '${TMPDIR:-/tmp}' is mounted with 'noexec', re-run with TMPDIR=/var/tmp $0" >&2
    exit 1
fi

if [[ "$NEED_ROOT" -eq 0 ]]; then
    printf '%s\n' "$VERSION_INFO"
    exit 0
fi

echo "📦 Verified: $VERSION_INFO"
echo ""

# ==============================================================================
# --- Execution ---
# ==============================================================================

RUN_CMD=("$LOCAL_FILE" "${SETUP_ARGS[@]}")
if [[ "$EUID" -ne 0 ]]; then
    RUN_CMD=(sudo "${RUN_CMD[@]}")
fi

printf "🚀 Running: "
printf '%q ' "${RUN_CMD[@]}"
printf '\n'
echo "----------------------------------------------------------"

if ! "${RUN_CMD[@]}"; then
    echo "----------------------------------------------------------"
    echo "❌ Error: eggs-setup failed." >&2
    exit 1
fi

echo "----------------------------------------------------------"
if [[ "$IS_UNINSTALL" -eq 1 ]]; then
    echo "🧹 Penguins' Eggs uninstalled successfully!"
else
    echo "🎉 Penguins' Eggs installed! Available commands: eggs, chef, wizard"
fi
