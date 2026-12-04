{ config, lib, ... }:
let
  inherit (lib) mkOption types;

  normalizeKey = lib.replaceStrings [ "<LEADER>" "<Leader>" ] [ "<leader>" "<leader>" ];

  keymapType = types.submodule {
    options = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Disabled keymaps are not created, but their key still counts for conflicts.";
      };
      action = mkOption {
        type = types.nullOr (types.either types.str types.attrs);
        default = null;
        description = "Null makes this entry a which-key group.";
      };
      desc = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
      icon = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
      hidden = mkOption {
        type = types.bool;
        default = false;
      };
      opts = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Extra keymap options such as silent, remap, buffer, expr.";
      };
    };
  };

  # attrsOf would merge attributes of the same key, so duplicates are rejected here instead.
  mapsType = lib.mkOptionType {
    name = "keymapTable";
    description = "maps.<mode>.<key>; each key may be defined in only one place";
    check = lib.isAttrs;
    merge =
      loc: defs:
      let
        flat = lib.concatMap (
          def:
          lib.concatLists (
            lib.mapAttrsToList (
              mode: keys:
              lib.mapAttrsToList (key: value: {
                inherit mode value;
                key = normalizeKey key;
                inherit (def) file;
              }) keys
            ) def.value
          )
        ) defs;

        byMode = lib.mapAttrs (_: es: lib.groupBy (e: e.key) es) (lib.groupBy (e: e.mode) flat);

        conflicts = lib.concatLists (
          lib.mapAttrsToList (
            mode: keys:
            lib.concatLists (
              lib.mapAttrsToList (
                key: es:
                lib.optional (lib.length es > 1)
                  "  maps.${mode}.\"${key}\" defined in: ${lib.concatMapStringsSep ", " (e: toString e.file) es}"
              ) keys
            )
          ) byMode
        );
      in
      if conflicts != [ ] then
        throw ''
          ${lib.showOption loc}: keymaps are defined in more than one place:
          ${lib.concatStringsSep "\n" conflicts}
        ''
      else
        lib.mapAttrs (
          _: keys:
          lib.mapAttrs (
            key: es: keymapType.merge (loc ++ [ key ]) [ { inherit (lib.head es) file value; } ]
          ) keys
        ) byMode;
  };

  entries = lib.concatLists (
    lib.mapAttrsToList (
      mode: keys: lib.mapAttrsToList (key: km: km // { inherit mode key; }) keys
    ) config.maps
  );

  active = lib.filter (e: e.enable) entries;

  keymaps = map (e: {
    inherit (e) mode key action;
    options = e.opts // lib.optionalAttrs (e.desc != null) { inherit (e) desc; };
  }) (lib.filter (e: e.action != null) active);

  whichKeyEntry =
    e:
    {
      __unkeyed-1 = e.key;
      inherit (e) mode;
    }
    // (
      if e.action == null then
        { group = e.desc; }
      else
        lib.optionalAttrs (e.desc != null) { inherit (e) desc; }
    )
    // lib.optionalAttrs (e.icon != null) { inherit (e) icon; }
    // lib.optionalAttrs e.hidden { hidden = true; };

  whichKeySpec = map whichKeyEntry (lib.filter (e: e.desc != null || e.action != null) active);
in
{
  options.maps = mkOption {
    type = mapsType;
    default = { };
    description = "Keymaps declared as maps.<mode>.<key>, registered with which-key automatically.";
  };

  config = {
    keymaps = keymaps;
    plugins.which-key.settings.spec = whichKeySpec;
  };
}
