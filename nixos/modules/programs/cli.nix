{ inputs, pkgs, ... }:

{
  imports = [
    inputs.aeonix.nixosModules.default
  ];

  programs = {
    fish.enable = true;
    aeonix.enable = true;
    neovim.enable = true;
  };

  environment.systemPackages = with pkgs; [
    wget
    curl
    jq
    htop
    fzf
    zoxide
    lsd
    fetch

    ffmpeg
    poppler-utils

    astroterm
    tuios
  ];
}
