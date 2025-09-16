{ pkgs, ... }:
{
  #fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-emoji
    noto-fonts-extra
    liberation_ttf
    fira-code
    fira-code-symbols
    inter-nerdfont
    nerd-fonts.ubuntu-sans
    nerd-fonts.ubuntu-mono
    nerd-fonts.noto
    ibm-plex
    cascadia-code
    terminus_font
    terminus_font_ttf
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  programs = {
    nh.enable = true;
    # basic programs
    adb.enable = true;
    #zsh.enable = true;
    #obs-studio.enable = true;
    kdeconnect.enable = true;
    nano.enable = false;
    git.enable = true;
    bash = {
      enable = true;
      promptInit = ''
        export PS1="\[\e[31m\][\[\e[m\]\[\e[38;5;172m\]\u\[\e[m\]@\[\e[38;5;153m\]\h\[\e[m\] \[\e[38;5;214m\]\W\[\e[m\]\[\e[31m\]]\[\e[m\]\\$ "
      '';
    };
    ssh = {
      startAgent = true;
      enableAskPassword = true;
    };
  };

  environment.variables = {
    SSH_ASKPASS_REQUIRE = "prefer";
  };

  # for pipewire
  security.rtkit.enable = true;

  services = {
    # SERVICES
    printing.enable = true;
    pulseaudio.enable = false;
    xserver = {
      enable = true;
      xkb = {
        layout = "us,gr";
        variant = "";
        options = "grp:alt_shift_toggle";
      };
      excludePackages = with pkgs; [
        xterm
      ];
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      #jack.enable = true;
      #media-session.enable = true;
    };
    # possibly needed for portals
    flatpak.enable = true;

    mullvad-vpn.enable = true;
  };
  # user base
}
