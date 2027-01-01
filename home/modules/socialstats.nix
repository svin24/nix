# YouTube + X analytics collector from ~/dev/socialstats.
# Installs the binary and a daily systemd user timer running `socialstats fetch`.
# Needs ~/.config/socialstats/client_secret.json and `socialstats auth` first.
{ inputs, ... }:
{
  imports = [ inputs.socialstats.homeManagerModules.default ];

  programs.socialstats = {
    enable = true;
    interval = "daily";
  };
}
