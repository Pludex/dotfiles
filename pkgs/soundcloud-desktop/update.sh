set -euo pipefail

REPO_ROOT="${REPO_ROOT:-$PWD}"
cd "${PKG_DIR:?PKG_DIR is not set}"

repo="zxcloli666/SoundCloud-Desktop"
version=$(curl -sfL "https://github.com/$repo/releases/latest/download/latest.json" | jq -r '.version')
version="${version#v}"

if [ -f sources.json ] && [ "$(jq -r '.version' sources.json)" = "$version" ] && [ "${1:-}" != "--force" ]; then
        echo "Already at $version"
        exit 0
fi

prefetch() {
        local url="https://github.com/$repo/releases/download/$version/soundcloud-desktop_${version}_$1.AppImage"
        local hash
        hash=$(nix store prefetch-file --json "$url" | jq -r '.hash')
        jq -n --arg url "$url" --arg hash "$hash" '{url: $url, hash: $hash}'
}

jq -n \
        --arg version "$version" \
        --argjson x86 "$(prefetch amd64)" \
        --argjson arm "$(prefetch aarch64)" \
        '{version: $version, "x86_64-linux": $x86, "aarch64-linux": $arm}' >sources.json.tmp

mv sources.json.tmp sources.json
(cd "$REPO_ROOT" && nix fmt -- "pkgs/soundcloud-desktop/sources.json")
echo "Updated to $version"
