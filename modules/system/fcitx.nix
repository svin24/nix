# fcitx5 owns layouts (EN/GR) and Mozc. Keep a single XKB base layout in
# desktop.nix so Plasma does not also bind Alt+Shift / Shift+Alt.
{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-mozc
        fcitx5-gtk
        qt6Packages.fcitx5-configtool
        kdePackages.fcitx5-qt
      ];
      ignoreUserConfig = true;
      settings = {
        inputMethod = {
          "Groups/0" = {
            Name = "Western";
            "Default Layout" = "us";
            DefaultIM = "keyboard-us";
          };
          "Groups/0/Items/0" = {
            Name = "keyboard-us";
            Layout = "us";
          };
          "Groups/0/Items/1" = {
            Name = "keyboard-gr";
            Layout = "gr";
          };
          "Groups/1" = {
            Name = "Japanese";
            "Default Layout" = "us";
            DefaultIM = "mozc";
          };
          "Groups/1/Items/0" = {
            Name = "mozc";
            Layout = "us";
          };
          GroupOrder = {
            "0" = "Western";
            "1" = "Japanese";
          };
        };
        globalOptions = {
          Hotkey = {
            EnumerateWithTriggerKeys = false;
            EnumerateSkipFirst = false;
            ModifierOnlyKeyTimeout = 250;
          };
          # Disable Ctrl+Space / leftover Shift_L so they do not fight the
          # enumerate keys. Both press orders: hold Alt tap Shift, or hold
          # Shift tap Alt. Group switch is Super+space (not Shift+space).
          "Hotkey/TriggerKeys" = { };
          "Hotkey/AltTriggerKeys" = { };
          "Hotkey/EnumerateForwardKeys" = {
            "0" = "Shift+Alt_L";
            "1" = "Alt+Shift_L";
          };
          "Hotkey/EnumerateBackwardKeys" = {
            "0" = "Shift+Alt_R";
            "1" = "Alt+Shift_R";
          };
          "Hotkey/EnumerateGroupForwardKeys" = {
            "0" = "Super+space";
            "1" = "space+Super";
          };

          Behavior = {
            # First IM in the group (keyboard-us) is the inactive fallback.
            # fcitx saves DefaultIM as the last *active* IM (keyboard-gr) even
            # after switching back to English; ActiveByDefault would restore it.
            ActiveByDefault = false;
            ShareInputState = "All";
            PreeditEnabledByDefault = true;
            ShowInputMethodInformation = true;
            CompactInputMethodInformation = true;
            ShowFirstInputMethodInformation = true;
            DefaultPageSize = 9;
            OverrideXkbOption = true;
            PreloadInputMethod = true;
          };
        };
        addons = {
          classicui.globalSection = {
            "Vertical Candidate List" = true;
            WheelForPaging = true;
            Font = "Noto Sans 11";
            MenuFont = "Noto Sans 11";
            TrayFont = "Noto Sans 10";
            Theme = "default-dark";
            DarkTheme = "default-dark";
            UseDarkTheme = true;
            PerScreenDPI = true;
            EnableFractionalScale = true;
          };
          mozc.globalSection = {
            InitialMode = "Hiragana";
            InputState = "FollowGlobalConfig";
            Vertical = true;
            ExpandMode = "On";
            PreeditCursorPositionAtBeginning = false;
          };
          xcb.globalSection = {
            "Allow Overriding System XKB Settings" = true;
          };
        };
      };
    };
  };

  environment.sessionVariables = {
    SDL_IM_MODULE = "fcitx";
  };
}
