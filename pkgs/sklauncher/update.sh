#!/usr/bin/env bash
set -euo pipefail

REPO_BASE="https://github.com/sklauncher/binaries/releases"
OUT_FILE="${PKG_DIR:?PKG_DIR is not set}/source.json"
REPO_ROOT="${REPO_ROOT:-$PWD}"
MANIFEST="stable-linux.yml"

for cmd in curl nix; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
                echo "error: '$cmd' not found on PATH" >&2
                exit 1
        fi
done

if [[ $# -ge 1 ]]; then
        manifest_url="${REPO_BASE}/download/v${1#v}/${MANIFEST}"
else
        manifest_url="${REPO_BASE}/latest/download/${MANIFEST}"
fi

manifest="$(curl -fsSL "$manifest_url" | tr -d '\r')"

yaml_value() {
        printf '%s\n' "$manifest" | sed -n "s/^$1:[[:space:]]*//p" | head -n 1
}

json_value() {
        grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | cut -d'"' -f4
}

version="$(yaml_value version)"
filename="$(yaml_value path)"
sha512="$(yaml_value sha512)"

if [[ -z $version || -z $sha512 || $filename != *.AppImage ]]; then
        echo "error: unexpected manifest format at ${manifest_url}" >&2
        exit 1
fi

url="${REPO_BASE}/download/v${version}/${filename}"

echo "Prefetching ${url}..." >&2
prefetch="$(nix --extra-experimental-features nix-command store prefetch-file --json "$url")"
sha256="$(printf '%s' "$prefetch" | json_value hash)"
store_path="$(printf '%s' "$prefetch" | json_value storePath)"

actual_sha512="$(nix --extra-experimental-features nix-command hash file --type sha512 --sri "$store_path")"
if [[ $actual_sha512 != "sha512-${sha512}" ]]; then
        echo "error: sha512 mismatch for ${filename}" >&2
        echo "  expected: sha512-${sha512}" >&2
        echo "  actual:   ${actual_sha512}" >&2
        exit 1
fi

printf '{"url": "%s", "version": "%s", "sha256": "%s"}\n' "$url" "$version" "$sha256" >"$OUT_FILE"

(cd "$REPO_ROOT" && nix fmt -- "$OUT_FILE")

echo "Written to: $OUT_FILE" >&2
cat "$OUT_FILE"
