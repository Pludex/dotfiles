# AGENTS.md

## Scope

This file governs every change to Neovim keymaps in this repository.
Keymaps are declared only through the `maps` option defined in `maps.nix`.

## Hard rules

1. Every keymap, group, and reserved plugin key MUST be declared as `maps.<mode>.<key>`.
2. NEVER use any of the following to define a key:
   - the top-level `keymaps` list
   - `vim.keymap.set`, `vim.api.nvim_set_keymap`, or `vim.cmd("map ...")` in Lua
   - a plugin option that registers keys on its own (for example `plugins.lsp.keymaps`, `plugins.blink-cmp.settings.keymap`, `plugins.mini.modules.*.mappings`, `plugins.toggleterm.settings.open_mapping`, `plugins.nvim-surround.settings.keymaps`, `plugins.treesitter.settings.incremental_selection.keymaps`) unless the same key is also declared in `maps` with `managedBy`
   - `plugins.which-key.settings.spec`
3. NEVER create a new which-key group or change an existing group name without explicit approval from the user.
4. If no group fits the plugin or function you are working on, STOP. Make no edit and report what you found (see "When to stop").
5. Frequently used keys MUST be level-1 keys (`<leader>` plus a single key), not placed inside a group. See "Level-1 keys".

## How `maps.nix` works

- Shape: `maps.<mode>."<key>" = { ... };` with modes `n`, `i`, `v`, `x`, `s`, `o`, `c`, `t`.
- Always quote keys that contain `<`, `>`, `-`, or other special characters.
- Keys are normalized before conflict checks, so `<Leader>x`, `<LEADER>x`, and `<leader>x` are the same key, `<A-x>` equals `<M-x>`, and `<C-A>` equals `<C-a>`.
- The same normalized key in the same mode defined in two places is a build error. Never work around it by changing the spelling.
- Every entry is registered with which-key automatically from `desc`, `icon`, and `hidden`.

Fields:

| Field       | Meaning                                                                                                                     |
| ----------- | --------------------------------------------------------------------------------------------------------------------------- |
| `enable`    | `false` skips creating the keymap but the key still counts for conflicts. Use it to disable a key without freeing it.       |
| `action`    | String, or `{ __raw = ''lua''; }` for Lua. `null` plus no `managedBy` makes the entry a which-key group.                    |
| `desc`      | Description shown in which-key. For a group, this is the group name.                                                        |
| `icon`      | Optional nerd font icon.                                                                                                    |
| `hidden`    | Hide the entry from the which-key popup.                                                                                    |
| `opts`      | Extra keymap options such as `silent`, `remap`, `buffer`, `expr`.                                                           |
| `managedBy` | Config path of the plugin option that owns the key. The key is reserved and shown in which-key, but no keymap is generated. |

### Plain keymap

```nix
{
  maps.n."<leader>gg" = {
    action = "<CMD>LazyGit<CR>";
    desc = "LazyGit";
    icon = "󰊢 ";
    opts.silent = true;
  };
}
```

### Lua keymap

```nix
{
  maps.n."<leader>nH" = {
    action.__raw = ''
      function()
        require("snacks").notifier.show_history()
      end
    '';
    desc = "Snacks notification history";
    opts.silent = true;
  };
}
```

### Key owned by a plugin option

Use `managedBy` only when the key is configured inside a plugin's own option. The path must exist and the plugin must be enabled, otherwise an assertion fails.

```nix
{
  maps.n."<leader>ca" = {
    desc = "Code action";
    managedBy = [ "plugins" "lsp" "keymaps" "lspBuf" "<leader>ca" ];
  };
}
```

### Group

```nix
{
  maps.n."<leader>g" = {
    desc = "Git";
  };
}
```

## Level-1 keys

Keys used very often live directly under `<leader>` as a single key and are never nested in a group. Because of this, the single letters below MUST NOT be turned into group prefixes.

| Key         | Function                                                |
| ----------- | ------------------------------------------------------- |
| `<leader>e` | Yazi (current file)                                     |
| `<leader>E` | Yazi (cwd)                                              |
| `<leader>d` | Delete without copying to clipboard (normal and visual) |
| `<leader>/` | Toggle comment (managed by mini.comment)                |
| `<leader>W` | Format and write (conform)                              |

Rules:

- Before adding a new key, decide how often it will be used. If the user says it is used very often, or it is a core editing or navigation action, make it a level-1 key. Otherwise place it in a group.
- A level-1 key must not collide with any group prefix. Never use a single letter that is already a group prefix (`c`, `f`, `g`, `n`, `q`, `s`, `t`, `u`, `w`, `x`).
- If the user does not state the frequency and the function could fit either way, STOP and ask instead of guessing.
- Adding a new level-1 key requires adding a row to the table above in the same change.
- Moving a key between level 1 and a group requires explicit user approval.

## Group registry

Every `<leader>` key MUST be either a level-1 key listed in "Level-1 keys" or live under one of these groups.

| Prefix       | Group                 | Belongs here                                                                                    |
| ------------ | --------------------- | ----------------------------------------------------------------------------------------------- |
| `<leader>c`  | Code                  | LSP actions (code action, rename), formatting (conform), other code-level actions               |
| `<leader>f`  | Find / File           | Pickers and file operations (Telescope, live grep, buffers, recent files, Neo-tree, sudo write) |
| `<leader>g`  | Git                   | LazyGit, git history, blame                                                                     |
| `<leader>gh` | Hunks                 | Gitsigns hunk actions (stage, reset, preview)                                                   |
| `<leader>gd` | Diff                  | Gitsigns diff, Diffview                                                                         |
| `<leader>n`  | Notifications         | Noice, snacks notifier                                                                          |
| `<leader>q`  | Session               | Session save, restore, search, delete                                                           |
| `<leader>s`  | Search / Replace      | grug-far and other search-and-replace tools                                                     |
| `<leader>t`  | Terminal              | ToggleTerm and sending text to terminals                                                        |
| `<leader>u`  | UI / Toggles          | Colorizer, auto-save, treesitter-context, lz.n inspector, other toggles                         |
| `<leader>ue` | Direnv                | direnv commands                                                                                 |
| `<leader>w`  | Windows               | Window focus, splits, window pickers                                                            |
| `<leader>x`  | Diagnostics / Trouble | Trouble and diagnostics lists                                                                   |

Keys that do not start with `<leader>` (for example `<M-*>`, `<C-*>`, `gd`, `K`, `[d`, `]h`) need no group, but they still go through `maps`.

### Group declarations

Groups are declared in `maps` as entries with only `desc`. If a registry group is not declared yet, declare it before adding keys under it. This is the only case where adding a group entry is allowed without approval.

```nix
{
  maps.n = {
    "<leader>c".desc = "Code";
    "<leader>f".desc = "Find / File";
    "<leader>g".desc = "Git";
    "<leader>gh".desc = "Hunks";
    "<leader>gd".desc = "Diff";
    "<leader>n".desc = "Notifications";
    "<leader>q".desc = "Session";
    "<leader>s".desc = "Search / Replace";
    "<leader>t".desc = "Terminal";
    "<leader>u".desc = "UI / Toggles";
    "<leader>ue".desc = "Direnv";
    "<leader>w".desc = "Windows";
    "<leader>x".desc = "Diagnostics / Trouble";
  };
}
```

## Procedure for adding or changing a keymap

1. Identify the plugin and the exact function the key will trigger.
2. Decide the level. If the key will be used very often, use a level-1 key (see "Level-1 keys") and skip to step 5. Otherwise pick the group from the registry by function. Match on what the key does, not on the plugin name alone.
3. If the key is not under `<leader>`, skip to step 5.
4. If no group fits, STOP (see "When to stop").
5. Choose a key under the group prefix. Use a mnemonic letter, and for sub-groups (`gh`, `gd`, `ue`) put the key under that sub-prefix.
6. Search the whole repository for the normalized key in the same mode to make sure it is not already defined or reserved (including entries with `enable = false` and `managedBy`).
7. Declare it in `maps.<mode>` with at least `action` and `desc`. Add `opts.silent = true` unless the command needs output.
8. If the key is controlled by a plugin option, declare it with `managedBy` and `action = null`, and change the plugin option itself only if the key must move.
9. If you are moving or renaming an existing key, remove the old declaration. Do not leave both.
10. Evaluate the configuration (for example `nix flake check` or the project's usual build). A duplicate key or a bad `managedBy` path fails evaluation, so fix the cause instead of suppressing it.

## When to stop

STOP and make no edits when any of these is true:

- No group in the registry matches the plugin or the function of the key.
- The plugin's purpose is unclear, so you cannot tell which group applies.
- The only way to place the key is a new group, a renamed group, or a different prefix.
- The key could be level-1 or grouped and the user has not said how often it is used.
- The key conflicts with an existing declaration and resolving it would move or remove a key you were not asked to touch.

When you stop, reply with:

- the plugin and function you were working on
- the groups you considered and why each does not fit
- a proposed new group (prefix and name) for the user to approve

Do not partially apply the change, and do not fall back to `keymaps`, `vim.keymap.set`, or `plugins.which-key.settings.spec`.

## Style

- Code, identifiers, strings, and descriptions are in English.
- `desc` is short, starts with a capital letter, and is unique within its group.
- Do not add comments unless they explain a non-obvious reason.
- Keep one declaration per key; do not split the same key across files.
