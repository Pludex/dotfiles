set -eu

REPO_ROOT="${REPO_ROOT:-$PWD}"

out="$(nix build --no-link --print-out-paths .#msbuild-ls.passthru.fetch-deps)"
"$out" "${PKG_DIR:?PKG_DIR is not set}/deps.json"

(cd "$REPO_ROOT" && nix fmt -- "pkgs/msbuild-ls/deps.json")
