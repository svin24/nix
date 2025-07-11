{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../modules/base.nix
    #../../modules/kde.nix
    ../../modules/syspkg.nix
    ../../modules/games.nix
    ../../modules/aagl.nix
    ../../modules/nvf.nix
    ../../modules/virtualisation.nix
    inputs.home-manager.nixosModules.default
  ];

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    # AUTO CLEANUP
    optimise.automatic = true;
    optimise.dates = [ "weekly" ];
  };

  # Networking
  networking = {
    hostName = "holopc";

    networkmanager.enable = true;
    # Open ports in the firewall.
    # networking.firewall.allowedTCPPorts = [ ... ];
    # networking.firewall.allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    firewall.enable = true;
  };

  # Bootloader
  boot = {
    loader = {
      grub.device = "nodev";
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    # Enable "Silent Boot"
    consoleLogLevel = 0;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed
    loader.timeout = 0;
  };
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  zramSwap.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.android_sdk.accept_license = true;
  # Enable networking

  # Set your time zone.
  time.timeZone = "Europe/Athens";

  # Select internationalisation properties.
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
  };

  # programs.neovim = {
  #   enable = true;
  #   vimAlias = true;
  #   viAlias = true;
  # };

  # BLUETOOTH
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
      };
    };
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {
    users.john = {
      isNormalUser = true;
      description = "John";
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
        "input"
        "libvirtd"
        "adbusers"
      ];
      subUidRanges = [
        {
          startUid = 100000;
          count = 65536;
        }
      ];
      subGidRanges = [
        {
          startGid = 100000;
          count = 65536;
        }
      ];
      #packages = with pkgs; [];
    };
  };

  # Home manager
  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users = {
      "john" = import ./home.nix;
    };
    backupFileExtension = "hmbackup";
  };

  environment.shellAliases = {
    #vim = "nvim";
  };

  environment.sessionVariables = {
    EDITOR = "nvim";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  #   pinentryPackage="qt";
  # };

  security.sudo.extraRules = [
    {
      users = [ "john" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ]; # "SETENV" # Adding the following could be a good idea
        }
      ];
    }
  ];

  # AUTO UPDATES
  # system.autoUpgrade = {
  #   enable = true;
  #   flake = inputs.self.outPath;
  #   flags = [
  #     "--update-input"
  #     "nixpkgs"
  #     "-L" # print build logs
  #   ];
  #   dates = "daily";
  #   randomizedDelaySec = "45min";
  # };

  #services.sunshine = {
  #  enable = true;
  #  autoStart = true;
  #  capSysAdmin = true; # only needed for Wayland -- omit this when using with Xorg
  #  openFirewall = true;
  #};
  system.stateVersion = "25.05"; # Did you read the comment?
}
