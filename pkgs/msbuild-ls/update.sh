set -eu

REPO_ROOT="${REPO_ROOT:-$PWD}"
PKG_DIR="${PKG_DIR:?PKG_DIR is not set}"
SOURCE_FILE="$PKG_DIR/source.json"
DEPS_FILE="$PKG_DIR/deps.json"
DEPS_REV_FILE="$PKG_DIR/deps.rev"

fmt_files() {
        (cd "$REPO_ROOT" && nix fmt -- "$@")
}

owner=$(jq -r .owner "$SOURCE_FILE")
repo=$(jq -r .repo "$SOURCE_FILE")
old_rev=$(jq -r .rev "$SOURCE_FILE")
deps_rev=$(cat "$DEPS_REV_FILE" 2>/dev/null || true)

rev=$(git ls-remote "https://github.com/$owner/$repo" HEAD | cut -f1)
if [ -z "$rev" ]; then
        echo "cannot resolve HEAD of $owner/$repo" >&2
        exit 1
fi

if [ "$rev" = "$old_rev" ] && [ "$rev" = "$deps_rev" ]; then
        fmt_files "$SOURCE_FILE"
        echo "$PKG_NAME is up to date at $rev"
        exit 0
fi

if [ "$rev" != "$old_rev" ]; then
        hash=$(nix store prefetch-file --unpack --json \
                "https://github.com/$owner/$repo/archive/$rev.tar.gz" | jq -r .hash)

        jq --arg rev "$rev" --arg hash "$hash" '.rev = $rev | .hash = $hash' \
                "$SOURCE_FILE" >"$SOURCE_FILE.tmp"
        mv "$SOURCE_FILE.tmp" "$SOURCE_FILE"
        fmt_files "$SOURCE_FILE"
fi

out="$(nix build --no-link --print-out-paths .#msbuild-ls.passthru.fetch-deps)"
"$out" "$DEPS_FILE"
fmt_files "$DEPS_FILE"

echo "$rev" >"$DEPS_REV_FILE"
