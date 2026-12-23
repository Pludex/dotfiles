repo="https://github.com/daedlock/hyperbox"

# Follow the redirect instead of using the rate-limited GitHub API.
latest=$(curl -fsSLo /dev/null -w '%{url_effective}' "$repo/releases/latest")
tag=${latest##*/}
version=${tag#v}
base="$repo/releases/download/$tag"

manifest=$(curl -fsSL "$base/assets.linux-x86_64.json")
portable=$(jq -er '.[] | select(.Type == "Portable") | .RelativeFileName' <<<"$manifest")
sums=$(curl -fsSL "$base/SHA256SUMS")

# The manifest omits the version that the uploaded asset name carries, so try both forms.
file=""
hex=""
for name in "$portable" "${portable/#Hyperbox-/Hyperbox-$version-}"; do
        hex=$(awk -v f="$name" '$2 == f { print $1 }' <<<"$sums")
        if [[ -n $hex ]]; then
                file=$name
                break
        fi
done
if [[ -z $file ]]; then
        echo "$PKG_NAME: no checksum for $portable in $tag" >&2
        exit 1
fi

# SRI form without the nix CLI, whose subcommands differ between Nix and Lix.
hash="sha256-$(printf '%s' "${hex^^}" | basenc --base16 --decode | base64 --wrap=0)"

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
jq -n --arg version "$version" --arg url "$base/$file" --arg hash "$hash" \
        '{ version: $version, url: $url, hash: $hash }' >"$tmp"

if cmp -s "$tmp" "$PKG_DIR/source.json"; then
        echo "$PKG_NAME is up to date ($version)"
else
        install -m644 "$tmp" "$PKG_DIR/source.json"
        echo "$PKG_NAME updated to $version"
fi
