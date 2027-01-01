{ pkgs, ... }:
{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Restricted options (substituters, trusted-public-keys) from a client
      # `--option` are ignored unless the caller is trusted. john is the
      # machine owner and already has passwordless sudo.
      trusted-users = [ "john" ];
      extra-substituters = [
        "https://cachix.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      ];
    };
    optimise.automatic = true;
    optimise.dates = [ "weekly" ];
  };

  nixpkgs.config = {
    allowUnfree = true;
    android_sdk.accept_license = true;
  };

  networking = {
    wireguard.enable = true;
    networkmanager.enable = true;
    firewall.enable = true;
  };

  time.timeZone = "Europe/Athens";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "el_GR.UTF-8";
    LC_IDENTIFICATION = "el_GR.UTF-8";
    LC_MEASUREMENT = "el_GR.UTF-8";
    LC_MONETARY = "el_GR.UTF-8";
    LC_NAME = "el_GR.UTF-8";
    LC_NUMERIC = "el_GR.UTF-8";
    LC_PAPER = "el_GR.UTF-8";
    LC_TELEPHONE = "el_GR.UTF-8";
    LC_TIME = "el_GR.UTF-8";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
      };
    };
  };

  hardware.amdgpu.initrd.enable = true; # early KMS so Plymouth isn't stuck on simpledrm

  boot = {
    loader = {
      limine.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 0;
    };
    plymouth = {
      enable = true;
      theme = "bgrt";
      extraConfig = ''
        DeviceTimeout=30
      '';
    };

    consoleLogLevel = 0;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];
    kernelPackages = pkgs.linuxPackages_latest;
  };

  programs = {
    # Stock nvim for root/sudo. The user session's nvim is the svin-nvim pin,
    # which is earlier on PATH, so EDITOR=nvim still opens that config.
    neovim = {
      enable = true;
      defaultEditor = true;
      vimAlias = true;
    };
    nh.enable = true;
    tack.enable = true;
    nano.enable = false;

    git = {
      enable = true;
      # Never use SSH for GitHub. User sessions also rewrite this in home/modules/base.nix.
      config.url."https://github.com/".insteadOf = [
        "ssh://git@github.com/"
        "git@github.com:"
      ];
    };
    bash = {
      enable = true;
      promptInit = ''
        export PS1="\[\e[31m\][\[\e[m\]\[\e[38;5;172m\]\u\[\e[m\]@\[\e[38;5;153m\]\h\[\e[m\] \[\e[38;5;214m\]\w\[\e[m\]\[\e[31m\]]\[\e[m\]\\$ "
      '';
    };
    ssh = {
      startAgent = true;
      # Plasma points this at ksshaskpass. Git uses SSH_ASKPASS for HTTPS
      # prompts, and that dialog fails (portal app id) and blocks push.
      enableAskPassword = false;
    };
  };

  environment.systemPackages = [
    pkgs.sbctl
    pkgs.wireguard-tools
  ];

  services.mullvad-vpn.enable = true;
  # hamachid 2.1.0.203 segfaults in glibc 2.44's loader, and that failed unit
  # makes `nh os switch` exit 4. Haguichi only exists to drive that daemon.
  programs.haguichi.enable = false;
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=john" ];
  };
  services.sshd.enable = true;
  zramSwap.enable = true;

  virtualisation.docker.enable = true;
}
