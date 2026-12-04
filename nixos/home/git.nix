{ ... }:

{
  programs.git = {
    enable = true;

    settings = {
      init.defaultBranch = "main";

      user = {
        name = "aeodom";
        email = "m.mr.6711.1.26@gmail.com";
      };
    };
  };

  programs.lazygit = {
    enable = true;
    enableFishIntegration = true;
  };
}
