#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/Avaneesh-Inamdar/Stream-Tube-Desktop"
OUT_FILE="${PKG_DIR:?PKG_DIR is not set}/input.json"
REPO_ROOT="${REPO_ROOT:-$PWD}"

if ! command -v nix >/dev/null 2>&1; then
        echo "error: 'nix' not found on PATH - needed to compute sha256 hashes" >&2
        exit 1
fi

if [[ $# -ge 1 && $1 != "amd64" ]]; then
        echo "error: upstream only publishes an amd64 AppImage, got '$1'" >&2
        exit 1
fi

latest_url="$(curl -fsSL -o /dev/null -w '%{url_effective}' "${REPO_URL}/releases/latest")"
version="${latest_url##*/v}"

if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+ ]]; then
        echo "error: could not parse version from ${latest_url}" >&2
        exit 1
fi

url="${REPO_URL}/releases/download/v${version}/StreamTube-${version}-x86_64.AppImage"

echo "Prefetching ${url}..." >&2
sha256="$(nix store prefetch-file --json "$url" | grep -o '"hash":"[^"]*"' | cut -d'"' -f4)"

cat >"$OUT_FILE" <<EOF
{
  "amd64": {"url": "${url}", "version": "${version}", "sha256": "${sha256}"}
}
EOF

(cd "$REPO_ROOT" && nix fmt -- "$OUT_FILE")

echo "Written to: $OUT_FILE" >&2
cat "$OUT_FILE"
