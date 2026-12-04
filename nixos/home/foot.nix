
{ ... }:

{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        font = "Iosevka Nerd Font Propo:size=7.3";
        shell = "/run/current-system/sw/bin/fish";

        pad = "25x20";
        initial-window-size-chars = "90x30";

        dpi-aware = "yes";
        selection-target = "clipboard";
        resize-by-cells = "no";

        include = "~/.config/foot/themes/noctalia";
      };

      cursor = {
        style = "block";
        blink = "yes";
      };

      scrollback = {
        lines = 200000;
        indicator-position = "none";
      };

      mouse.hide-when-typing = "yes";

      bell = {
        urgent = "no";
        notify = "no";
      };

      csd.preferred = "none";

      url = {
        launch = "xdg-open \${url}";
      };
    };
  };
}

