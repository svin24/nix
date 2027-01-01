# Jovian / SteamOS Gaming Mode + Plasma session switching on NixOS

Research date: 2027-01-01. Target device: ROG Ally Z1E (`rogbee`). Goal: Steam Gaming Mode first, Plasma as desktop, SteamOS-like switching.

Primary sources used: Jovian-NixOS `development` (HEAD `b4aac7aebdba55550b1d4b04ccb524b9ed325313`, last push 2026-12-23), Valve `steamos-manager` v26.4.1, nixpkgs `nixos-unstable` modules, GitHub discussions/issues, and public NixOS configs.

## What does Jovian-NixOS actually do to prioritize the SteamOS/gamescope session?

### Takeaway
`jovian.steam.autoStart = true` is the SteamOS-like path: it takes over the display manager, autologins SDDM into `gamescope-wayland`, and wires `steamos-manager` so Steam’s “Switch to Desktop” can relogin into Plasma. Without `autoStart`, Gaming Mode is only a selectable session and “Switch to Desktop” does not switch sessions.

### Cited Findings
- Official preferred path is autostart: `jovian.steam.autoStart = true` auto-starts the Steam Deck UI and “also enables use of the Switch to Desktop option.” Returning from desktop is documented as “logout or exit from your desktop environment.” — [Jovian configuration.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/configuration.md)
- Official Plasma 6 snippet:

```nix
{
  services.desktopManager.plasma6.enable = true;

  jovian.steam = {
    enable = true;
    autoStart = true;
    user = "yourname";
    desktopSession = "plasma";
  };
}
```

  Session name semantics match `services.displayManager.defaultSession`. — [Jovian steam.html](https://jovian-experiments.github.io/Jovian-NixOS/steam.html); [docs/steam.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/steam.md)
- `jovian.steam.enable = true` alone only enables Steam Deck UI tooling. Manual Gaming Mode is “select Gaming Mode in the Display Manager” or `start-gamescope-session` on a VT. Nested `gamescope-session` inside a desktop has higher latency. Without autostart, “Switch to Desktop” “will not work as intended, instead it will close Steam.” — [docs/configuration.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/configuration.md); [docs/steam.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/steam.md)
- Current `modules/steam/autostart.nix` (development) does all of the following only under `mkIf cfg.autoStart`:
  - `services.displayManager.autoLogin.enable = true` and `user = cfg.user`
  - `services.displayManager.sddm.enable = true`, `sddm.autoLogin.relogin = true`, `sddm.wayland.enable = true`
  - `services.displayManager.defaultSession = "gamescope-wayland"`
  - `display-manager` `ExecStartPre` removes `/etc/sddm.conf.d/zzt-steamos-temp-login.conf` (“replicate vendor failsafe”)
  - writes empty `/etc/sddm.conf.d/holo.conf` (“tell steamos-manager it's allowed to manage our session”)
  - user oneshot `jovian-setup-desktop-session` runs `steamosctl set-default-desktop-session ${cfg.desktopSession}.desktop` after `steamos-manager.service`
  - enables `steamos-manager-session-cleanup` on `graphical-session.target`
  - drop-in on `gamescope-session` that forces `PATH` unset and copies `XKB_DEFAULT_*`
  - `xdg.portal.configPackages = mkDefault [ pkgs.jovianPackages.gamescope-session ]`
  — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- If `desktopSession` is unset while `autoStart` is on, Jovian warns that Switch to Desktop will relaunch Gaming Mode. If `desktopSession` is set while `autoStart` is off, Jovian warns that `desktopSession` has no effect. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- `jovian.steam.enable` (even without autostart) installs Valve’s gamescope session, `steamos-manager`, and related units; registers `pkgs.jovianPackages.gamescope-session` as a display-manager session; enables `services.inputplumber`; and uses Jovian’s Steam Deck client (`pkgs.jovianPackages.steam`). — [modules/steam/steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- Jovian’s `gamescope-session` package is Valve’s session (`version = "3.17.2-1"`), installs `share/wayland-sessions/gamescope-wayland.desktop`, and sets `passthru.providedSessions = [ "gamescope-wayland" ]`. — [pkgs/gamescope-session/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/gamescope-session/default.nix)
- Valve `steamos-manager` v26.4.1 treats a session as managed only if a marker file exists. Upstream looks in `/usr/lib/sddm/sddm.conf.d` for `holo.conf` or legacy `steamos.conf`. Jovian patches that prefix to `/etc/sddm.conf.d`. — [session.rs v26.4.1](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs); [fix-sddm-config-path.patch](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/steamos-manager/fix-sddm-config-path.patch); [pkgs/steamos-manager/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/steamos-manager/default.nix)
- Switch-to-desktop writes a temporary SDDM drop-in `[Autologin] Session=<desktop>.desktop` then stops `graphical-session.target`. Game mode session name inside steamos-manager is hard-coded as `gamescope-wayland.desktop`. Default desktop session fallback is `plasma.desktop`. — [session.rs v26.4.1](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs)
- Temporary session files are `zzt-holo-temp-login.conf`, or legacy `zzt-steamos-temp-login.conf` if that legacy file already exists. Default-login-mode files are `zz-holo-autologin.conf` / legacy `zz-steamos-autologin.conf`. Cleanup removes both temp names. — [session.rs v26.4.1](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs)
- SteamOS vendor `holo.conf` is not empty: it sets Wayland, `Relogin=true`, `Session=gamescope-wayland.desktop`, `User=deck`. Jovian’s marker file is empty; NixOS SDDM options supply autologin/session/relogin. — [evlaV/holo holo.conf](https://github.com/evlaV/holo/blob/61a9b66e/holo-session-selection/holo.conf); [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- In late February / March 2026 Jovian switched session handling from greetd to SDDM to follow SteamOS/Steam. Maintainers: “steamos-manager now handles session switching via SDDM”; “We've had to change how we handle it to follow suit, and we're now using SDDM as they do.” — [issue #552](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/552) (2026-02-26); [issue #555](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/555) (2026-03-03); [issue #561](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/561) (2026-03-12)
- Maintainer K900 (2026-05-30): “steamos-manager assumes the SDDM setup.” Replacing SDDM would require custom steamos-manager DM integration. Alternative: enable autostart and boot to desktop by default. — [issue #576](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/576)

### Inferences
- Prioritization is SDDM autologin + `defaultSession = "gamescope-wayland"` + `Relogin=true`, not a custom Jovian greeter. After Plasma logout, SDDM logs back into Gaming Mode because that is the default session.
- The empty `holo.conf` is a permission/capability marker for steamos-manager, not the actual autologin config. NixOS writes the real SDDM settings to `/etc/sddm.conf.d/00-nixos.conf`.
- Current Jovian boot failsafe still deletes only the legacy temp filename `zzt-steamos-temp-login.conf`. With current steamos-manager naming, a leftover `zzt-holo-temp-login.conf` would not be removed by that `ExecStartPre`. Session-start cleanup (`steamos-manager-session-cleanup`) does remove both names.

### Gaps
- No public confirmation on 2027-01-01 of whether current Jovian + steamos-manager 26.4.1 actually writes `zzt-holo-temp-login.conf` on a live switch, versus still hitting the legacy name.
- Jovian docs still do not mention SDDM by name on the Steam/configuration pages; the SDDM requirement is in module source and GitHub issues.

## Which display manager is required? Why does plasma-login-manager fail?

### Takeaway
SteamOS-like switching requires SDDM. Jovian `autoStart` enables SDDM itself. Plasma Login Manager reads `/etc/plasmalogin.conf.d`, not `/etc/sddm.conf.d`, so steamos-manager cannot drive it. Enabling both display managers conflicts on NixOS.

### Cited Findings
- `jovian.steam.autoStart` description: “Traditional Display Managers cannot be enabled in conjunction with this option.” — [steam.html options](https://jovian-experiments.github.io/Jovian-NixOS/steam.html); [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- Current autostart module sets `services.displayManager.sddm.enable = true`. Comment: “Valve uses the default X11 greeter, but ideally you'd never see it anyway and the closure size impact is significantly less this way.” It still sets `wayland.enable = true`. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- NixOS SDDM writes config to `/etc/sddm.conf.d/00-nixos.conf` and, when autologin is on, sets `Autologin.Relogin` from `services.displayManager.sddm.autoLogin.relogin` (default `false`; Jovian sets it `true`). — [nixos-unstable sddm.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/services/display-managers/sddm.nix)
- NixOS Plasma Login Manager writes `/etc/plasmalogin.conf.d/00-nixos-defaults.conf` and `99-user.conf`, and aliases `plasmalogin.service` to `display-manager.service`. — [nixos-unstable plasma-login-manager.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/services/display-managers/plasma-login-manager.nix)
- Current nixos-unstable `plasma6.nix` does **not** auto-enable Plasma Login Manager. It registers Plasma session packages, sets `defaultSession = mkDefault "plasma"`, and configures SDDM package/theme defaults without enabling SDDM. — [nixos-unstable plasma6.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/services/desktop-managers/plasma6.nix)
- NixOS wiki still documents Plasma Login Manager as the default display manager to enable alongside Plasma on 26.05+. — [NixOS wiki KDE](https://wiki.nixos.org/wiki/KDE) (page dated 2026-12-17); [Plasma Login Manager wiki](https://wiki.nixos.org/wiki/Plasma_Login_Manager) (2026-11-09)
- Discussion #610 (2026-12-02/03): user enabled `plasma-login-manager` + `jovian.steam.enable` without autostart; “Switch to desktop” hung on “Switching to desktop...”; `steamosctl switch-to-desktop-mode` returned `Permission denied (os error 13)`. A later reply said the permission error was from running the command over SSH. Author later reported PLM worked for their laptop workflow after copying Jovian’s SDDM plumbing and leaving autologin off, calling it “unstable ground.” Maintainer K900: “I'd be open to a PR that separates the actual session bits and the autologin/session switch stuff better.” — [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- Same thread, community reply: session-switch plumbing is gated on `autoStart` and wired for SDDM; `holo.conf` must exist; after `nixos-rebuild switch` without reboot, `display-manager` may still be plasma-login-manager. — [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- ihaveamac in #610 (2026-12-03): “Switch from plasma-login-manager to sddm. This is what SteamOS uses and expects (mainly steamos-manager), and so I think Jovian-NixOS also needs it.” — [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- Working configs force PLM off when using Jovian autostart:
  - GradientOS: `services.displayManager.plasma-login-manager.enable = lib.mkForce false;` plus `jovian.steam.autoStart = true` and `desktopSession = "plasma"`. — [hosts/erika/default.nix](https://raw.githubusercontent.com/gradientvera/GradientOS/master/hosts/erika/default.nix); [hosts/neith-deck/default.nix](https://raw.githubusercontent.com/gradientvera/GradientOS/master/hosts/neith-deck/default.nix)
  - tadeucruz: “Jovian's autoStart runs its own SDDM … so the desktop module's display manager must be forced off”. — [modules/jovian.nix](https://raw.githubusercontent.com/tadeucruz/nixos-config/main/modules/jovian.nix)
  - NyCodeGHG Steam Deck config: `displayManager.plasma-login-manager.enable = lib.mkForce false;` with `desktopSession = "plasma"`. — [hosts/steamdeck/configuration.nix](https://raw.githubusercontent.com/NyCodeGHG/dotfiles/main/hosts/steamdeck/configuration.nix)
- After the 2026 SDDM switch, forcing SDDM off broke Gaming Mode boot. K900: “Don't force SDDM to false.” — [issue #555](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/555)
- Custom greetd autologin into Gamescope stopped working for Switch to Desktop after steamos-manager took over session switching. — [issue #561](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/561)
- Issue #563 (2026-03-21): Switch to Desktop relaunched Gamescope because a leftover `/etc/sddm.conf` from an older NixOS install overrode drop-ins; also the flake was effectively on 25.11 rather than unstable. Removing `/etc/sddm.conf` fixed switching. — [issue #563](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/563)

### Inferences
- plasma-login-manager fails for SteamOS switching because steamos-manager writes SDDM drop-ins under `/etc/sddm.conf.d` and checks for `holo.conf` there (after Jovian’s path patch). PLM never reads those files.
- Official docs still show only `plasma6.enable` + Jovian autostart, with no PLM disable. That matches current plasma6.nix, which does not enable PLM. If a host profile or the wiki recipe enables PLM, autostart’s SDDM enable will collide.
- Two DMs cannot both own `display-manager.service`. Enabling PLM and letting autostart enable SDDM is an evaluation/runtime conflict, which is why configs use `lib.mkForce false` on PLM.

### Gaps
- No Jovian assertion was found that errors if PLM/greetd/GDM is enabled together with `autoStart`; the option text says they “cannot” be combined, but enforcement appears to be NixOS DM exclusivity plus runtime breakage.
- Discussion #610 author claimed a hacked PLM setup could return to the login screen. That is one user report, not a supported Jovian path, and it does not implement SteamOS autologin switching.
- Whether current Plasma 6 installer ISOs enable PLM by default was not re-checked beyond plasma6.nix and the wiki.

## Exact current option names and session names (`jovian.steam.autoStart`, `desktopSession = "plasma"`, SDDM, etc.)

### Takeaway
Current names are `jovian.steam.enable`, `jovian.steam.autoStart`, `jovian.steam.user`, `jovian.steam.desktopSession = "plasma"`. Gaming Mode session is `gamescope-wayland`. Plasma Wayland is `plasma`; Plasma X11 is `plasmax11`. Old name `plasmawayland` is invalid.

### Cited Findings
- Options and defaults:
  - `jovian.steam.enable` default `false`
  - `jovian.steam.autoStart` default `false`
  - `jovian.steam.user` type string, no default (required for autostart)
  - `jovian.steam.desktopSession` default `null`, example `"plasma"`
  - `jovian.steam.environment` attrset of strings
  — [steam.html](https://jovian-experiments.github.io/Jovian-NixOS/steam.html); [options.html](https://jovian-experiments.github.io/Jovian-NixOS/options.html)
- `desktopSession` is checked against `config.services.displayManager.sessionData.sessionNames`. Invalid names fail eval with the list of valid sessions. To keep Switch to Desktop relaunching Gaming Mode, docs say set it to `"gamescope-wayland"`. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- Maintainer samueldr, 2023-08-24: session name is `"plasma"`, previously `"plasmawayland"`. — [discussion #179](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/179)
- 2026-01-14 confirmation on the same thread: `plasmawayland` errors; valid values listed were `gamescope-wayland`, `plasma`, `plasmax11`. — [discussion #179](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/179)
- nixpkgs Plasma 6 wiki: Wayland session is default; X11 session name is `plasmax11`. — [NixOS wiki KDE](https://wiki.nixos.org/wiki/KDE)
- Jovian Gaming Mode session name is `gamescope-wayland`. Autostart sets `defaultSession = "gamescope-wayland"`. steamos-manager game mode target is `gamescope-wayland.desktop`. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix); [gamescope-session default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/gamescope-session/default.nix); [session.rs](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs)
- Related AMD option used on handhelds: `jovian.hardware.has.amd.gpu = true`. Official device modules are only `jovian.devices.steamdeck` and `jovian.devices.steammachine`. There is no upstream `jovian.devices.ally-z1e`. — [options.html](https://jovian-experiments.github.io/Jovian-NixOS/options.html); GitHub `modules/devices` listing on 2027-01-01
- `unlsycn/flakes` ROG Ally host used `jovian.devices.ally-z1e.enable = true` in a pinned commit; that option is not in upstream Jovian device modules. That config used `desktopSession = "gnome"`, not Plasma. — [unlsycn jovian.nix](https://raw.githubusercontent.com/unlsycn/flakes/fab12af404de1b52d144a5bbc215ea9014a9a779/system/hosts/x86_64-linux/rogue/jovian.nix); [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- steamos-manager rejects desktop session names containing `gamescope`. Setting `desktopSession = "gamescope-wayland"` now fails `jovian-setup-desktop-session` with `Invalid desktop session gamescope-wayland.desktop`. Issue opened 2026-09-26 and still open as of that day’s last comment; K900 was unsure a patch was the right fix. — [issue #586](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/586); [session.rs `is_valid_desktop_session_name`](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs)
- Jovian option text still says to set `desktopSession` to `"gamescope-wayland"` to keep Switch to Desktop relaunching Gaming Mode. That instruction conflicts with current steamos-manager validation. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix); contradicted by [issue #586](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/586)

### Inferences
- For SteamOS-like Plasma switching the current working tuple is: Plasma 6 enabled, PLM not enabled, `autoStart = true`, `user = "<login>"`, `desktopSession = "plasma"`. SDDM is enabled by Jovian.
- `plasmax11` is the documented X11 Plasma session if Wayland desktop input is broken; Ally reports in #530 tried both.
- Leaving `desktopSession` unset is the supported “no desktop” behavior according to current steamos-manager, because `"gamescope-wayland"` is no longer a valid desktop session name.

### Gaps
- Issue #586 was last updated 2026-09-26; this research did not find a later fix on `development` as of 2026-12-23 HEAD. Whether a Deck with unset `desktopSession` still relaunches Gaming Mode on Switch to Desktop was not re-tested.
- Exact current valid `sessionNames` list on a Plasma 6 + Jovian system was not evaluated locally (builds were out of scope).

## How do people return from Plasma to Gaming Mode?

### Takeaway
With Jovian autostart, official method is log out of Plasma; SDDM relogin returns to `gamescope-wayland`. People also add a desktop shortcut that logs out or runs `steamosctl switch-to-game-mode`. There is no official Jovian “Return to Gaming Mode” package option.

### Cited Findings
- Official: “To go back to the Steam Deck interface from the desktop interface, logout or exit from your desktop environment.” — [docs/configuration.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/configuration.md)
- Autostart sets SDDM `autoLogin.relogin = true` and default session `gamescope-wayland`, so a Plasma logout with Relogin goes back to Gaming Mode. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix); [sddm.nix Relogin semantics](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/services/display-managers/sddm.nix)
- kokada blog (2025-09-15) installed a Plasma desktop file “Return to Gaming Mode” whose `exec` was `qdbus org.kde.Shutdown /Shutdown org.kde.Shutdown.logout`. That post predates the 2026 SDDM switch but matches the logout model. — [kokada.dev](https://kokada.dev/blog/from-gaming-rig-to-personal-computer-my-journey-with-nixos-and-jovian/)
- Current thiagokokada config uses a different shortcut: `exec = "steamosctl switch-to-game-mode"`. — [modules/nixos/games/jovian.nix](https://raw.githubusercontent.com/thiagokokada/nix-configs/master/modules/nixos/games/jovian.nix)
- Valve/Jovian `holo-session-select` is deprecated and wraps `steamosctl`. Current Jovian-packaged script (holo-session-selection 1.2-1):
  - `gamescope` → `steamosctl set-default-login-mode game` then `steamosctl switch-to-game-mode`
  - `plasma` / `plasma-wayland` → `steamosctl switch-to-desktop-mode plasma.desktop`
  - persistent plasma variants also set default login mode to desktop
  — fetched from Jovian PKGBUILDs-mirror tag used by the package; older SteamOS mirror script at [evlaV/holo holo-session-select](https://raw.githubusercontent.com/evlaV/holo/61a9b66e/holo-session-selection/holo-session-select) is similar but maps bare `plasma` to X11
- Jovian Steam FHS env includes `holo-session-selection` so the Steam client can still call the compatibility script. — [pkgs/steam/fhsenv.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/steam/fhsenv.nix); [pkgs/holo-session-selection/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/holo-session-selection/default.nix)
- steamos-manager `switch_to_login_mode(Game)` sets a temporary session to `gamescope-wayland.desktop` and logs out. — [session.rs](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs)
- If autostart is off, configuration docs say pick Gaming Mode in the display manager or run `start-gamescope-session`. — [docs/configuration.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/configuration.md)
- Discussion #610 Option A (desktop-first, no autostart): do not use Steam’s Switch to Desktop; leave Gamescope via session stop / `loginctl terminate-session` and return to the SDDM greeter. — [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)

### Inferences
- On a stock autostart + Plasma setup, Plasma’s normal Log Out is the SteamOS-like return path, because Relogin + default Gaming Mode session recreates Steam Deck behavior.
- `steamosctl switch-to-game-mode` is the explicit API; logout works only while default login mode remains game and Relogin stays true.
- A leftover `Relogin=false` in an extra SDDM drop-in would make logout show the greeter instead of Gaming Mode. Bazzite issue #6401 (updated 2026-12-26) documents that class of SDDM Relogin failure on Fedora; it is not a Jovian report, but the same SDDM mechanism applies. — [bazzite#6401](https://github.com/ublue-os/bazzite/issues/6401)

### Gaps
- No Jovian source was found that installs Valve’s `Return.desktop` Plasma shortcut by default.
- Whether Plasma’s handheld/gamepad UI on Ally can log out without a keyboard was not documented in the sources above.
- No Ally-specific confirmation that logout-from-Plasma reliably returns to Gaming Mode with HHD running.

## What hacks exist around steamos-manager, sddm.conf.d/holo.conf, session select files?

### Takeaway
The supported knobs are autostart + SDDM + `holo.conf`. Community hacks boot into desktop by writing session-select state or an SDDM autologin override, or by copying Jovian’s autostart bits onto another DM. Maintainers treat Gaming Mode as the intended boot session.

### Cited Findings
- Jovian writes empty `/etc/sddm.conf.d/holo.conf` only when `autoStart` is true. — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- steamos-manager `is_session_managed()` is existence of that marker (after Jovian’s path patch). Without it, SessionManagement is not offered. — [session.rs](https://gitlab.steamos.cloud/holo/steamos-manager/-/raw/v26.4.1/steamos-manager/src/session.rs); [discussion #610 explanation](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- Discussion #488 (2025-02-28): no official option to prefer Desktop at boot. K900: if the primary use is desktop, use a normal DM; gamescope-session still works. samueldr: staying close to SteamOS means the gaming device starts in the gaming session; a documented workaround is acceptable. — [discussion #488](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/488)
- Hack from #488 / kokada: write `~/.config`/`xdg.stateFile."steamos-session-select"` with the desktop session name so boot goes to desktop. kokada snippet:

```nix
xdg.stateFile."steamos-session-select" = {
  text = config.jovian.steam.desktopSession;
};
```

  — [kokada.dev](https://kokada.dev/blog/from-gaming-rig-to-personal-computer-my-journey-with-nixos-and-jovian/); [discussion #488](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/488)
- 2026-03-03 comment on #488: `steamosctl set-default-login-mode desktop` is now available. — [discussion #488](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/488)
- Current thiagokokada hack for boot-to-desktop writes `/etc/sddm.conf.d/z-jovian-login-override.conf` with `[Autologin] Session=${desktopSession}.desktop`, and uses NixOS specialisations `game-mode` / `desktop-mode`. — [jovian.nix](https://raw.githubusercontent.com/thiagokokada/nix-configs/master/modules/nixos/games/jovian.nix)
- Discussion #610 hack: keep `plasma-login-manager`, do not autologin, copy Jovian pieces (`holo.conf`, temp-login cleanup, `jovian-setup-desktop-session`, gamescope-session drop-in). Author said this returned them to the PLM login screen. — [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- Issue #576: without autostart, Switch to Desktop does nothing useful; K900 said enable autostart and then configure boot-to-desktop if that is the goal. — [issue #576](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/576)
- `jovian-setup-desktop-session` exists because “Steam overrides this SOMETIMES seemingly for no reason so we need to force it back to the user's choice.” — [autostart.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/autostart.nix)
- March 2026 boot hang: `jovian-setup-desktop-session` waited on a steamos-manager race; enabling Plasma changed timing enough to boot; upstream issue referenced. PR #565 “steamos-manager, cecd: fix dbus activation” merged 2026-04-03. — [issue #564](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/564); [PR #565](https://github.com/Jovian-Experiments/Jovian-NixOS/pull/565)
- Issue #561: a desktop user service bound to `graphical-session.target` (Noctalia) stayed active in Gamescope and made `steamosctl switch-to-desktop-mode` fail. — [issue #561](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/561)

### Inferences
- `steamos-session-select` as a state file is a SteamOS-era hack. Current control plane is `steamosctl set-default-login-mode` plus SDDM drop-ins `zz-holo-autologin.conf` / `zzt-*-temp-login.conf`. Old state-file recipes may no longer match current steamos-manager.
- SDDM drop-in filename order matters: a `z-*.conf` override can beat NixOS `00-nixos.conf` for boot session, which is why thiagokokada uses `z-jovian-login-override.conf`.
- Extra `graphical-session.target` services can break switching even when SDDM and `holo.conf` are correct.

### Gaps
- No primary source was found proving the 2025 `xdg.stateFile."steamos-session-select"` hack still works with steamos-manager 26.4.1.
- Whether `steamosctl set-default-login-mode desktop` persists across reboot on Jovian was not verified from Jovian docs.
- Current on-disk names after a successful Plasma switch (`zz-holo-autologin.conf` vs leftover temp files) were not observed on hardware.

## Can this be done without Jovian using nixpkgs gamescopeSession alone? What is missing?

### Takeaway
nixpkgs `programs.steam.gamescopeSession` can start a Big Picture/gamescope session from a display manager next to Plasma. It does not provide SteamOS Gaming Mode, `steamos-manager` session switching, or Jovian’s `gamescope-wayland` session. Ally users who left Jovian still lacked a working “Desktop Mode” switcher.

### Cited Findings
- Current nixos-unstable `programs.steam.gamescopeSession` builds `steam-gamescope`:

```text
gamescope --steam ${gamescopeSession.args} -- steam ${gamescopeSession.steamArgs}
```

  Default `steamArgs` are `-tenfoot` and `-pipewire-dmabuf`. It registers session name `steam` via `share/wayland-sessions/steam.desktop`. Description: “Run a GameScope driven Steam session from your display-manager.” — [nixos-unstable steam.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/programs/steam.nix)
- nixpkgs PR that added this option said a SteamOS session was deliberately not used “since there is no way to exit the session from the UI.” — [nixpkgs PR #187507](https://github.com/NixOS/nixpkgs/pull/187507)
- kokada (2025-09-15): nixpkgs gamescopeSession gives “an almost SteamOS experience” but “the integration is partial and there is no support for things like pairing new Bluetooth controllers in settings.” — [kokada.dev](https://kokada.dev/blog/from-gaming-rig-to-personal-computer-my-journey-with-nixos-and-jovian/)
- Jovian Gaming Mode is a different stack: Valve `gamescope-session` 3.17.2-1, `gamescope-wayland.desktop`, systemd user units (`gamescope-session.service`, `steam-launcher.service`, mangoapp, ibus), gamescope/holo portals, `steamos-manager`, `powerbuttond`, `vpower`, Steam Deck client. — [steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix); [gamescope-session default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/pkgs/gamescope-session/default.nix)
- Discussion #530 (ROG Ally, 2025-12 to 2026-02): after leaving Jovian for “normal NixOS' Gamescope session,” the author still needed “how to correctly set the Desktop Mode switcher in Game Mode.” Best fallback was Plasma default session and manually switching to the Steam session, which needed a keyboard. Later they got “Jovian Game Mode with HHD” working, but Ally Steam input in desktop mode remained problematic; final 2026-02-07 note: they could not make it work fully. — [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- Same Ally reporter: Jovian `steam.nix` enables inputplumber; they had to `services.inputplumber.enable = lib.mkForce false` to use HHD. Current published Ally config uses Jovian autostart + `desktopSession = "plasma"` + SDDM comments, and forces inputplumber off. — [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530); [hhd#267](https://github.com/hhd-dev/hhd/issues/267); [bbh-ally-nixos configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- nixpkgs gained a ChimeraOS `gamescope-session` package via PR #591655 (merged 2026-11-29). That package is the common `gamescope-session-plus` layer and “does not provide a login session by itself.” It is not Valve’s Deck `gamescope-session` and is not wired to `programs.steam.gamescopeSession`. — [nixpkgs PR #591655](https://github.com/NixOS/nixpkgs/pull/591655)
- Public nixpkgs-only examples combine SDDM + Plasma 6 + `programs.steam.gamescopeSession.enable = true`, then pick the Steam session from the display manager. They do not implement Switch to Desktop. — [ashkitten desktop.nix](https://github.com/ashkitten/nixos-config/blob/master/desktop.nix); [GPD Win Max 2 gist](https://gist.github.com/AcouBass/12b148d98b21347ba562aa3a2df074f3)

### Inferences
- Without Jovian, Plasma + nixpkgs gamescopeSession is a dual-session login-manager setup: boot Plasma or Steam from SDDM/PLM, switch by logging out. Steam’s in-UI “Switch to Desktop” will not drive SDDM.
- Missing pieces versus SteamOS/Jovian: Deck UI client/session script, `gamescope-wayland` session name, `steamos-manager` SessionManagement, `holo.conf`/SDDM temp login files, Relogin autologin loop, gamescope WSI/portals/environment, and SteamOS manager integrations (Bluetooth pairing UI, TDP, etc.).
- For `rogbee`, HHD vs Jovian’s forced inputplumber is a separate conflict from session switching, but it showed up on the same Ally Jovian setups.

### Gaps
- No source showed a complete nixpkgs-only Ally config with working in-Gaming-Mode “Switch to Desktop” into Plasma.
- Whether ChimeraOS `gamescope-session-steam` is packaged in nixpkgs as of 2027-01-01 was not confirmed; the common-layer PR says sessions come from other repositories.
- Nested gamescope inside Plasma is documented by Jovian as higher latency; nixpkgs-only nested use was not researched in depth.

## Current Jovian flake input URL and whether it tracks nixos-unstable

### Takeaway
Use `github:Jovian-Experiments/Jovian-NixOS` (default branch `development`). It tracks `nixos-unstable` and asserts NixOS >= 27.05. Stable NixOS is not a supported target.

### Cited Findings
- Flake input URL used by current public configs: `github:Jovian-Experiments/Jovian-NixOS`. Examples: thiagokokada, GradientOS, and many others found by code search. Some pin `/development` or a commit. — [thiagokokada flake.nix](https://github.com/thiagokokada/nix-configs/blob/master/flake.nix); [GradientOS flake.nix](https://github.com/gradientvera/GradientOS/blob/master/flake.nix); GitHub code search 2027-01-01
- Jovian `flake.nix`: `nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"`. Module output is `nixosModules.default` / `nixosModules.jovian`. Overlay is `overlays.default`. — [Jovian flake.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/flake.nix)
- Jovian `flake.lock` on development: nixpkgs `original.ref = "nixos-unstable"`, locked rev `78cc855faf4382e44b781c23bf9f456b924ef0e2`, lastModified 2026-11-27. — [Jovian flake.lock](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/flake.lock)
- Repo default branch is `development`. Last push 2026-12-23 (`b4aac7ae`, decky-loader bump). — GitHub API 2027-01-01
- Getting started: “Only the `unstable` channel is supported.” Import `./modules` or use flakes. Docs site getting-started matches. — [docs/getting-started.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/getting-started.md); [getting-started.html](https://jovian-experiments.github.io/Jovian-NixOS/getting-started.html)
- FAQ: prefer `nixos-unstable`; older stable is more likely to break. — [docs/FAQ.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/FAQ.md)
- `modules/default.nix` assertion: `Jovian NixOS requires NixOS unstable (version >= 27.05)`. — [modules/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/default.nix)
- Common consumer pattern: `jovian-nixos.inputs.nixpkgs.follows = "nixpkgs"` so Jovian uses the host unstable pin. thiagokokada lock of Jovian was `835a406a` (2026-12-13), with nixpkgs followed. — thiagokokada flake.nix/lock; issue #563 shows follows to `nixpkgs-unstable` as the maintainer-endorsed mixed-flake fix
- Issue #563: building Jovian against 25.11 produced wrong SDDM/KWin and broken Switch to Desktop. K900: use latest nixos-unstable. — [issue #563](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/563)
- Jovian README: useful for a Steam Deck-like experience on other x86_64 devices; official known hardware docs only list Valve Steam Deck. — [README.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/README.md); [getting-started.md](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/docs/getting-started.md)

### Inferences
- For this NixOS workspace, which already uses nixos-unstable, the matching Jovian input is `github:Jovian-Experiments/Jovian-NixOS` with `inputs.nixpkgs.follows = "nixpkgs"`.
- Jovian’s own lock can lag the host’s nixpkgs; following host nixpkgs is the usual way to keep one unstable set, but Jovian’s assertion is on NixOS version >= 27.05, not on a specific nixpkgs rev.
- Ally support is community/generic AMD handheld use, not an official Jovian device module.

### Gaps
- No official Jovian binary cache URL was verified in this pass.
- Whether `github:Jovian-Experiments/Jovian-NixOS/development` vs bare repo URL differs was not material: default branch is already `development`.
- No evaluation was run to confirm current nixpkgs 27.05 unstable + Jovian HEAD still builds.

## Working example configs (session switching excerpts)

Official docs (Plasma 6 + autostart):

```nix
services.desktopManager.plasma6.enable = true;
jovian.steam = {
  enable = true;
  autoStart = true;
  user = "yourname";
  desktopSession = "plasma";
};
```

Source: [steam.html](https://jovian-experiments.github.io/Jovian-NixOS/steam.html)

Steam Deck, current PLM conflict handled:

```nix
jovian.steam = {
  enable = true;
  autoStart = true;
  user = "marie";
  desktopSession = "plasma";
};
services.displayManager.plasma-login-manager.enable = lib.mkForce false;
```

Source: [NyCodeGHG steamdeck configuration.nix](https://raw.githubusercontent.com/NyCodeGHG/dotfiles/main/hosts/steamdeck/configuration.nix)

Handheld + HHD, PLM forced off:

```nix
services.displayManager.plasma-login-manager.enable = lib.mkForce false;
jovian.steam.autoStart = true;
jovian.steam.user = "vera";
jovian.steam.desktopSession = "plasma";
services.handheld-daemon.enable = true;
```

Source: [GradientOS hosts/erika/default.nix](https://raw.githubusercontent.com/gradientvera/GradientOS/master/hosts/erika/default.nix)

ROG Ally attempt (Jovian autostart + Plasma + HHD, inputplumber forced off). Author later said Ally Steam input in desktop mode was not fully solved:

```nix
services.displayManager.sddm.enable = false; # comment in file: cannot use with jovian gamescope session
# current Jovian autostart actually enables SDDM; this line is stale relative to 2026 SDDM switch
jovian.steam = {
  enable = true;
  autoStart = true;
  user = "fenglengshun";
  desktopSession = "plasma";
};
services.handheld-daemon.enable = true;
services.inputplumber.enable = lib.mkForce false;
```

Source: [bayazidbh bbh-ally-nixos configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); status in [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)

Return-to-game shortcut currently used by kokada’s config:

```nix
exec = "steamosctl switch-to-game-mode";
```

Source: [thiagokokada jovian.nix](https://raw.githubusercontent.com/thiagokokada/nix-configs/master/modules/nixos/games/jovian.nix)

## Known breakage relevant to rogbee

- plasma-login-manager + Jovian Switch to Desktop: hang / permission errors; SDDM required. [discussion #610](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/610)
- Forcing SDDM off after March 2026: Gaming Mode does not start. [issue #555](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/555)
- greetd instead of SDDM: Switch to Desktop hangs. [issue #561](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/561)
- Leftover `/etc/sddm.conf`: Switch to Desktop relaunches Gamescope. [issue #563](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/563)
- `desktopSession = "gamescope-wayland"` rejected by steamos-manager. [issue #586](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/586)
- `desktopSession = "plasmawayland"` invalid; use `"plasma"`. [discussion #179](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/179)
- Jovian enables inputplumber; conflicts with HHD on Ally unless forced off. [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530); [steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- User services on `graphical-session.target` can survive into Gamescope and break switching. [issue #561](https://github.com/Jovian-Experiments/Jovian-NixOS/issues/561)
- Jovian requires nixos-unstable >= 27.05. [modules/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/default.nix)
- Official docs still omit SDDM/PLM details; wiki Plasma installs often enable PLM separately. [steam.html](https://jovian-experiments.github.io/Jovian-NixOS/steam.html); [KDE wiki](https://wiki.nixos.org/wiki/KDE)

## Remaining uncertainties

- Live confirmation on Ally hardware was not done.
- Whether `steamos-session-select` state-file boot-to-desktop still works.
- Whether Jovian’s boot cleanup of only `zzt-steamos-temp-login.conf` is sufficient with steamos-manager 26.4.1 holo temp filenames.
- Whether issue #586 was fixed after 2026-09-26; last Jovian push checked was 2026-12-23 and the issue remained the latest public report found.
- No official Jovian Ally Z1E module exists; `devices.ally-z1e` appears only in a third-party fork/config.
