{ pkgs, ... }:
let
  plugins = with pkgs; [
    # Mixing & FX
    lsp-plugins
    dragonfly-reverb
    x42-plugins

    # Instruments
    surge-xt
    dexed
    sfizz
    geonkick
  ];
in
{
  home.packages = [ pkgs.reaper ] ++ plugins;

  home.file = {
    ".config/REAPER/UserPlugins/reaper_sws-x86_64.so".source =
      "${pkgs.reaper-sws-extension}/UserPlugins/reaper_sws-x86_64.so";
    ".config/REAPER/UserPlugins/reaper_reapack-x86_64.so".source =
      "${pkgs.reaper-reapack-extension}/UserPlugins/reaper_reapack-x86_64.so";
  };

  home.sessionVariables = {
    VST_PATH = "$HOME/.vst:/usr/lib/vst:/usr/local/lib/vst:$HOME/.nix-profile/lib/vst";
    VST3_PATH = "$HOME/.vst3:/usr/lib/vst3:/usr/local/lib/vst3:$HOME/.nix-profile/lib/vst3";
    CLAP_PATH = "$HOME/.clap:/usr/lib/clap:/usr/local/lib/clap:$HOME/.nix-profile/lib/clap";
    LV2_PATH = "$HOME/.lv2:/usr/lib/lv2:/usr/local/lib/lv2:$HOME/.nix-profile/lib/lv2";
  };
}
