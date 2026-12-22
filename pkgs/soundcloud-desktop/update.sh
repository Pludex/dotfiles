#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${REPO_ROOT:-$PWD}"
cd "${PKG_DIR:?PKG_DIR is not set}"

repo="zxcloli666/SoundCloud-Desktop"
latest_json=$(curl -sfL "https://github.com/$repo/releases/latest/download/latest.json")

version=$(printf '%s\n' "$latest_json" | jq -r '.version // empty')
version="${version#v}"
: "${version:?Could not determine latest version}"

if [ -f sources.json ] && [ "$(jq -r '.version // empty' sources.json)" = "$version" ] && [ "${1:-}" != "--force" ]; then
        echo "Already at $version"
        exit 0
fi

trap 'rm -f sources.json.tmp' EXIT

prefetch() {
        local platform="$1"
        local url raw hash

        url=$(printf '%s\n' "$latest_json" | jq -r --arg p "$platform" '.platforms[$p].url // empty')
        : "${url:?Missing url for platform $platform}"

        raw=$(nix store prefetch-file --json "$url")
        hash=$(printf '%s\n' "$raw" | jq -r '.hash // empty')

        if [ -z "$hash" ] || [ "$hash" = "null" ]; then
                echo "Error: failed to get valid hash for $url" >&2
                return 1
        fi

        jq -n --arg url "$url" --arg hash "$hash" '{url: $url, hash: $hash}'
}

x86=$(prefetch "linux-x86_64")
arm=$(prefetch "linux-aarch64")

jq -n \
        --arg version "$version" \
        --argjson x86 "$x86" \
        --argjson arm "$arm" \
        '{version: $version, "x86_64-linux": $x86, "aarch64-linux": $arm}' >sources.json.tmp

mv sources.json.tmp sources.json
(cd "$REPO_ROOT" && nix fmt -- "pkgs/soundcloud-desktop/sources.json")
echo "Updated to $version"
