# Define the shared interactive command-line environment; add shell behavior and
# everyday CLI integrations here, not desktop applications.
{ inputs, ... }:
{
  flake.modules.homeManager.shell = { pkgs, ... }: {
    imports = [ inputs.nix-index-database.homeModules.nix-index ];

    home.packages = with pkgs; [
      htop
      nix-output-monitor
      yazi
    ];

    programs = {
      direnv.enable = true;
      starship.enable = true;
      zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        history.share = true;
        initContent = ''
          # Up/Down skip commands imported from other running shells; Ctrl+R stays global.
          _local_history_movement() {
            zle set-local-history -n 1
            zle ".$WIDGET"
            local ret=$?
            zle set-local-history -n 0
            return $ret
          }
          zle -N up-line-or-history _local_history_movement
          zle -N down-line-or-history _local_history_movement
        '';
      };
      fzf = {
        enable = true;
        defaultOptions = [
          "--height 40%"
          "--border rounded"
        ];
      };
      nix-index-database.comma.enable = true;
    };
  };
}
