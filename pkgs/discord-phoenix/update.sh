channel="${CHANNEL:-stable}"
sources="$PKG_DIR/sources.json"

manifest=$(curl -fsSL "https://updates.discord.com/distributions/phoenix/manifests/latest?channel=$channel&platform=linux&arch=x64")
version=$(jq -er '.full.host_version | map(tostring) | join(".")' <<<"$manifest")

if [[ -f $sources && $(jq -r .version "$sources") == "$version" ]]; then
        echo "discord-phoenix is up to date at $version"
        exit 0
fi

url=$(jq -er .full.url <<<"$manifest")
sha256=$(jq -er .full.package_sha256 <<<"$manifest")
hash=$(nix hash to-sri --type sha256 "$sha256")

jq -n --arg version "$version" --arg url "$url" --arg hash "$hash" \
        '{version: $version, url: $url, hash: $hash}' >"$sources"
echo "discord-phoenix -> $version"
