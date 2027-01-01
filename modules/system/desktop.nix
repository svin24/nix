{ pkgs, ... }:
{
  # ibm-plex: Latin only (full set pulls every script pack).
  # jetbrains-mono: wait for nanoemoji hash fix on unstable (1e544d5).
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    liberation_ttf
    (ibm-plex.override {
      families = [
        "sans"
        "serif"
        "mono"
      ];
    })
  ];

  programs.kdeconnect.enable = true;
  security.rtkit.enable = true;

  # Client for org.freedesktop.secrets (KWallet/ksecretd, etc.). Many apps
  # dlopen libsecret-1.so.0; without it they fall back to local/file secrets.
  environment.systemPackages = [ pkgs.libsecret ];

  # KDE/UDisks2 automounts at /run/media/$USER/$LABEL. Removable disks are
  # passwordless once the session is active; extra internal drives and the
  # login-time automount (session not active yet) still go through polkit.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        subject.isInGroup("wheel") &&
        [
          "org.freedesktop.udisks2.filesystem-mount",
          "org.freedesktop.udisks2.filesystem-mount-system",
          "org.freedesktop.udisks2.filesystem-mount-other-seat"
        ].indexOf(action.id) !== -1
      ) {
        return polkit.Result.YES;
      }
    });
  '';

  services = {
    udisks2.enable = true;
    printing.enable = true;
    pulseaudio.enable = false;

    xserver = {
      enable = true;
      # Empty options: fcitx5 owns Alt+Shift / Shift+Alt (see modules/system/fcitx.nix).
      xkb = {
        layout = "us";
        variant = "";
        options = "";
      };
      excludePackages = with pkgs; [ xterm ];
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true; # 32-bit games / Wine
      pulse.enable = true;
    };

    flatpak.enable = true;
  };
}
