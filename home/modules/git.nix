{ ... }:
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "svin";
        email = "svin.main.24@gmail.com";
      };

      init.defaultBranch = "master";
      push.autoSetupRemote = true;
      pull.rebase = true;

      alias = {
        st = "status";
        co = "checkout";
        br = "branch";
        ci = "commit";
      };

      http = {
        lowSpeedLimit = 1000;
        lowSpeedTime = 60;
        postBuffer = 524288000;
      };
    };
  };
}
