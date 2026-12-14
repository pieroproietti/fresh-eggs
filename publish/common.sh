#!/bin/bash

COMMON_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
FRESH_EGGS_ROOT="$(cd -- "${COMMON_DIR}/.." && pwd)"
EGGS_REPO_DIR="${EGGS_REPO_DIR:-$(cd -- "${FRESH_EGGS_ROOT}/../penguins-eggs" 2>/dev/null && pwd || printf '%s' "${FRESH_EGGS_ROOT}/../penguins-eggs")}"

UNIVERSAL_ARCHS=(amd64 arm64 riscv64)

parse_publish_args() {
    RSYNC_EXTRA_ARGS=()
    DRY_RUN=0
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -n|--dry-run)
                RSYNC_EXTRA_ARGS+=("--dry-run")
                DRY_RUN=1
                shift
                ;;
            -h|--help)
                echo "Usage: $0 [--dry-run | -n]"
                echo "  --dry-run, -n   Preview rsync changes without modifying the remote mirror"
                exit 0
                ;;
            *)
                echo "❌ Error: Unsupported option '$1'." >&2
                echo "Usage: $0 [--dry-run | -n]" >&2
                exit 1
                ;;
        esac
    done
}

stage_universal_packages() {
    local stage_dir=$1
    local readme_name=$2
    local dist_dir="${EGGS_REPO_DIR}/dist"
    local docs_dir="${EGGS_REPO_DIR}/DOCS"
    local expected_version=""
    local arch latest_name pkg_version

    if [[ ! -d "$dist_dir" ]]; then
        echo "❌ Error: Build directory not found: $dist_dir" >&2
        echo "   Run 'make release' in ${EGGS_REPO_DIR} first." >&2
        return 1
    fi

    for arch in "${UNIVERSAL_ARCHS[@]}"; do
        latest_name="$(find "$dist_dir" -maxdepth 1 -type f -name "eggs-setup-[0-9]*-${arch}" -printf '%f\n' | sort -V | tail -n 1)"
        if [[ -z "$latest_name" || ! -s "${dist_dir}/${latest_name}" ]]; then
            echo "❌ Error: Missing universal installer for '${arch}' in ${dist_dir}." >&2
            echo "   Run 'make release' in ${EGGS_REPO_DIR} first." >&2
            return 1
        fi

        pkg_version="${latest_name#eggs-setup-}"
        pkg_version="${pkg_version%-"${arch}"}"
        if [[ -z "$expected_version" ]]; then
            expected_version="$pkg_version"
        elif [[ "$pkg_version" != "$expected_version" ]]; then
            echo "❌ Error: Version mismatch across architectures in ${dist_dir} (${expected_version} vs ${pkg_version} for ${arch})." >&2
            echo "   Run 'make release' in ${EGGS_REPO_DIR} so all architectures share the same release version." >&2
            return 1
        fi

        cp -a "${dist_dir}/${latest_name}" "${stage_dir}/${latest_name}"
        chmod 0755 "${stage_dir}/${latest_name}"
        echo "    ✅ Staged binary: ${latest_name}"
    done

    if [[ -n "$readme_name" ]]; then
        if [[ ! -s "${docs_dir}/${readme_name}" ]]; then
            echo "❌ Error: Missing documentation file: ${docs_dir}/${readme_name}" >&2
            return 1
        fi
        cp -a "${docs_dir}/${readme_name}" "${stage_dir}/${readme_name}"
        chmod 0644 "${stage_dir}/${readme_name}"
        echo "    ✅ Staged doc:    ${readme_name}"
    fi
}
