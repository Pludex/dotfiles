{ config, lib, ... }:
let
  inherit (lib) mkOption types;

  modifierNames = {
    A = "M";
    Alt = "M";
    M = "M";
    C = "C";
    Ctrl = "C";
    S = "S";
    Shift = "S";
    D = "D";
    Cmd = "D";
  };

  modifierOrder = [
    "C"
    "M"
    "S"
    "D"
  ];

  # Canonical form so equivalent spellings collide: <Leader>/<LEADER> -> <leader>,
  # <A-x>/<Alt-x> -> <M-x>, <C-A> -> <C-a>, <CR>/<cr> -> <cr>, and modifier order is fixed.
  # Keys outside <...> and keys with unknown modifiers are returned unchanged.
  normalizeKey =
    key:
    let
      m = builtins.match "<(.+)>" key;
    in
    if m == null then
      key
    else
      let
        body = builtins.head m;
        isDashKey = body == "-" || lib.hasSuffix "--" body;
        parts = lib.splitString "-" body;
        name = if isDashKey then "-" else lib.last parts;
        rawMods = if isDashKey then lib.filter (x: x != "") parts else lib.init parts;
        knownMods = lib.all (x: modifierNames ? ${x}) rawMods;
        mods = lib.filter (x: lib.elem x (map (r: modifierNames.${r}) rawMods)) modifierOrder;
        lname = lib.toLower name;
        keyName =
          if lname == "leader" then
            "leader"
          else if builtins.stringLength name == 1 then
            (if lib.elem "C" mods then lib.toLower name else name)
          else
            lname;
      in
      if !knownMods then
        key
      else if keyName == "leader" then
        "<leader>"
      else
        "<" + lib.concatStrings (map (x: x + "-") mods) + keyName + ">";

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
        description = "Null makes this entry a which-key group unless managedBy is set.";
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
      managedBy = mkOption {
        type = types.nullOr (types.listOf types.str);
        default = null;
        description = ''
          Config path that owns this key, from the config root, for example
          [ "plugins" "blink-cmp" "settings" "keymap" "<Tab>" ].
          The key is reserved and registered with which-key, but no keymap is generated.
        '';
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
  }) (lib.filter (e: e.action != null && e.managedBy == null) active);

  whichKeyEntry =
    e:
    {
      __unkeyed-1 = e.key;
      inherit (e) mode;
    }
    // (
      if e.action == null && e.managedBy == null then
        { group = e.desc; }
      else
        lib.optionalAttrs (e.desc != null) { inherit (e) desc; }
    )
    // lib.optionalAttrs (e.icon != null) { inherit (e) icon; }
    // lib.optionalAttrs e.hidden { hidden = true; };

  whichKeySpec = map whichKeyEntry (
    lib.filter (e: e.desc != null || e.action != null || e.managedBy != null) active
  );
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

    assertions = lib.concatMap (
      e:
      let
        path = e.managedBy;
        name = "maps.${e.mode}.\"${e.key}\"";
        pathStr = lib.concatMapStringsSep " " (p: "\"${p}\"") path;
      in
      [
        {
          assertion = lib.hasAttrByPath path config;
          message = "${name}: managedBy [ ${pathStr} ] does not exist.";
        }
      ]
      ++ lib.optional (lib.length path >= 2 && lib.head path == "plugins") {
        assertion = lib.attrByPath (lib.take 2 path ++ [ "enable" ]) false config;
        message = "${name}: managedBy refers to plugin '${lib.elemAt path 1}', which is not enabled.";
      }
    ) (lib.filter (e: e.managedBy != null) entries);
  };
}
