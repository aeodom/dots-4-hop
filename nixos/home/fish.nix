{ ... }:

{
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set fish_greeting ""
      set -gx EDITOR nvim
      set -gx VISUAL nvim
    '';

    shellAliases = {
      pkgs = "sudoedit /etc/nixos/modules/programs/apps.nix";
      ls = "lsd";
      edit = "sudoedit";
    };
  };
}
