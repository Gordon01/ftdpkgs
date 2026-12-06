# Define the shared development environment; add developer tools and workflow
# preferences here, not host provisioning.
{
  flake.modules.homeManager.dev = { pkgs, ... }: {
    home.packages = with pkgs; [
      nixd
      nixfmt
      python3
    ];

    programs = {
      git.enable = true;
      git.settings.user = {
        name = "Alexander Sergeev";
        email = "etc9053@gmail.com";
      };
      gh.enable = true;
      tmux = {
        enable = true;
        mouse = true;
        newSession = true;
        secureSocket = true;
      };
    };
  };
}
