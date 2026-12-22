manifest=$(curl -fsSL "https://github.com/ctdoteam1110/ctdozlite/releases/latest/download/latest.json")

sources=$(jq '
  if .schema_version != 1 then error("unsupported schema_version: \(.schema_version)") else . end
  | .version as $version
  | [.assets[] | select(.name == "ctdozlite-\($version)-x86_64.AppImage")] as $matches
  | if ($matches | length) != 1 then error("AppImage not found for \($version)") else $matches[0] end
  | if (.sha256 | test("^[0-9a-f]{64}$")) then . else error("invalid sha256") end
  | {$version, url: .browser_download_url, sha256}
' <<<"$manifest")

printf '%s\n' "$sources" >"${PKG_DIR:?}/sources.json"
