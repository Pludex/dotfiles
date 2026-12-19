{
  lib,
  pkgs,
  base,
  ...
}:
let
  luaKeywords = [
    "and"
    "break"
    "do"
    "else"
    "elseif"
    "end"
    "false"
    "for"
    "function"
    "goto"
    "if"
    "in"
    "local"
    "nil"
    "not"
    "or"
    "repeat"
    "return"
    "then"
    "true"
    "until"
    "while"
  ];

  escape = builtins.replaceStrings [ "\\" "\"" "\n" "\t" ] [ "\\\\" "\\\"" "\\n" "\\t" ];

  luaKey =
    k:
    if builtins.match "[A-Za-z_][A-Za-z0-9_]*" k != null && !(builtins.elem k luaKeywords) then
      k
    else
      "[\"${escape k}\"]";

  toLua =
    let
      go =
        indent: v:
        let
          inner = indent + "  ";
        in
        if v == null then
          "nil"
        else if builtins.isBool v then
          (if v then "true" else "false")
        else if builtins.isInt v || builtins.isFloat v then
          toString v
        else if builtins.isString v then
          "\"${escape v}\""
        else if builtins.isPath v then
          "\"${escape (toString v)}\""
        else if builtins.isList v then
          if v == [ ] then
            "{}"
          else
            "{\n${lib.concatMapStringsSep "\n" (x: "${inner}${go inner x},") v}\n${indent}}"
        else if builtins.isAttrs v then
          v.__raw or (
            if v == { } then
              "{}"
            else
              "{\n${
                lib.concatStringsSep "\n" (lib.mapAttrsToList (k: x: "${inner}${luaKey k} = ${go inner x},") v)
              }\n${indent}}"
          )
        else
          throw "toLua: unsupported type ${builtins.typeOf v}";
    in
    go "";

  luaBase = {
    inherit (base) base16Scheme opacity;
    font = base.fonts.monospace.name;
    font_size = base.fonts.sizes.terminal;
  };

  baseLua = pkgs.writeText "base.lua" ''
    local wezterm = require("wezterm")
    return ${toLua luaBase}
  '';

  weztermConfig = pkgs.runCommand "wezterm-config" { } ''
    mkdir -p $out
    cp -r --no-preserve=mode ${
      lib.cleanSourceWith {
        src = ./.;
        filter = path: _type: baseNameOf path != "default.nix";
      }
    }/. $out/
    cp ${baseLua} $out/base.lua
  '';
in
{
  stylix.targets.wezterm.enable = false;

  home.packages = [ pkgs.wezterm ];

  xdg.configFile."wezterm".source = weztermConfig;
}
