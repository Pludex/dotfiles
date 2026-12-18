{ config, pkgs, ... }:
let
  cfg = config;
  c = cfg.lib.stylix.colors;
  fg = name: "`e[38;2;${c."${name}-rgb-r"};${c."${name}-rgb-g"};${c."${name}-rgb-b"}m";
  fgBold = name: "`e[1;38;2;${c."${name}-rgb-r"};${c."${name}-rgb-g"};${c."${name}-rgb-b"}m";
  bg = name: "`e[48;2;${c."${name}-rgb-r"};${c."${name}-rgb-g"};${c."${name}-rgb-b"}m";

  isEnabled =
    name:
    let
      prog = cfg.programs.${name} or { };
    in
    prog.enable or false;

  hasKittyShell =
    let
      k = cfg.programs.kitty or { };
    in
    (k.enable or false) && (k.shellIntegration.enableFishIntegration or false);

  hasGhosttyShell =
    let
      g = cfg.programs.ghostty or { };
    in
    (g.enable or false) && (g.enableFishIntegration or false);

  initIf = name: snippet: pkgs.lib.optionalString (isEnabled name) snippet;
in
{
  home.packages = with pkgs; [
    powershell
  ];

  xdg.configFile."powershell/Microsoft.PowerShell_profile.ps1".text = ''
    # Prompt & tool integrations (guarded by Home Manager config)
    ${initIf "zoxide" ''
      if (Get-Command zoxide -ErrorAction SilentlyContinue) {
        Invoke-Expression (& { (zoxide init powershell | Out-String) })
      }
    ''}
    ${initIf "starship" ''
      if (Get-Command starship -ErrorAction SilentlyContinue) {
        Invoke-Expression (& starship init powershell)
      }
    ''}
    ${initIf "atuin" ''
      if (Get-Command atuin -ErrorAction SilentlyContinue) {
        Invoke-Expression (& atuin init powershell | Out-String)
      }
    ''}
    ${initIf "direnv" ''
      if (Get-Command direnv -ErrorAction SilentlyContinue) {
        Invoke-Expression (& direnv hook pwsh | Out-String)
      }
    ''}

    # PSReadLine: visual autocomplete, Stylix truecolor palette & keybindings
    if (Get-Module -ListAvailable -Name PSReadLine) {
      Import-Module PSReadLine

      Set-PSReadLineOption -EditMode Emacs
      Set-PSReadLineOption -PredictionSource HistoryAndPlugin
      Set-PSReadLineOption -PredictionViewStyle ListView
      Set-PSReadLineOption -BellStyle None
      Set-PSReadLineOption -HistoryNoDuplicates

      Set-PSReadLineOption -Colors @{
        Command                = "${fgBold "base0D"}"
        Parameter              = "${fg "base0E"}"
        String                 = "${fg "base0B"}"
        Number                 = "${fg "base09"}"
        Variable               = "${fg "base08"}"
        Operator               = "${fg "base0C"}"
        Keyword                = "${fgBold "base0E"}"
        Comment                = "${fg "base03"}"
        Type                   = "${fg "base0A"}"
        Error                  = "${fgBold "base08"}"
        Default                = "${fg "base05"}"
        InlinePrediction       = "${fg "base03"}"
        ListPrediction         = "${fg "base0C"}"
        ListPredictionSelected = "${bg "base02"}${fg "base05"}"
        Selection              = "${bg "base02"}${fg "base05"}"
      }

      Write-Host -NoNewline "`e[5 q"

      Set-PSReadLineKeyHandler -Key Tab -Function AcceptSuggestion
      Set-PSReadLineKeyHandler -Key Alt+a -Function MenuComplete
      Set-PSReadLineKeyHandler -Key Alt+c -Function Complete

      Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
      Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

      Set-PSReadLineKeyHandler -Key Ctrl+LeftArrow -Function BackwardWord
      Set-PSReadLineKeyHandler -Key Ctrl+RightArrow -Function ForwardWord

      Set-PSReadLineKeyHandler -Key Alt+e -Function Undo
      Set-PSReadLineKeyHandler -Key Alt+r -Function Redo
      Set-PSReadLineKeyHandler -Key Ctrl+Backspace -Function BackwardKillWord

      Set-PSReadLineKeyHandler -Key Ctrl+l -ScriptBlock {
        Write-Host -NoNewline "`e[3J`e[2J`e[H"
        [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
      }

      Set-PSReadLineKeyHandler -Key Alt+Enter -ScriptBlock {
        Write-Host -NoNewline "`e[?5h"
        Start-Sleep -Milliseconds 40
        Write-Host -NoNewline "`e[?5l"
        [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
      }
    }

    ${pkgs.lib.optionalString (isEnabled "fzf") ''
      if (Get-Module -ListAvailable -Name PSFzf) {
        Import-Module PSFzf
        Set-PsFzfOption -PSReadlineChordProvider 'Alt+q' -PSReadlineChordReverseHistory 'Ctrl+Spacebar'
      }
    ''}

    if (Get-Module -ListAvailable -Name Terminal-Icons) {
      Import-Module Terminal-Icons
    }

    ${initIf "eza" ''
      if (Get-Command eza -ErrorAction SilentlyContinue) {
        Remove-Item Alias:ls -ErrorAction SilentlyContinue
        function ls { eza --icons --group-directories-first @args }
        function ll { eza -la --icons --group-directories-first @args }
        function lt { eza --tree --level=2 --icons @args }
      }
    ''}

    ${initIf "lazygit" ''
      if (Get-Command lazygit -ErrorAction SilentlyContinue) {
        function lg { lazygit @args }
      }
    ''}

    # Optional terminal env hints when enabled in Home Manager
    ${pkgs.lib.optionalString (hasKittyShell || hasGhosttyShell) ''
      if ($env:TERM -eq 'xterm-kitty' -or $env:GHOSTTY_RESOURCES_DIR) {
        # Terminal shell integration is handled by the terminal emulator
      }
    ''}

    function take([string]$Path) {
      New-Item -ItemType Directory -Force -Path $Path | Out-Null
      Set-Location -Path $Path
      Write-Host "${fg "base0C"}▸ $(Get-Location)`e[0m"
    }
  '';
}
