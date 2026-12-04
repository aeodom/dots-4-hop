{ inputs, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # floorp, ghostty, mpv are installed from home/
    vesktop
    spotify
    loupe
    papers
    qalculate-gtk

    zed-editor

    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.localsend = {
    enable = true;
    openFirewall = true;
    package = pkgs.localsend;
  };
}
