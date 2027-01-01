# Existing handheld flakes and maintenance timers

Research date: 2027-01-01. Scope: public NixOS configs for handhelds, especially ROG Ally, that combine Steam Gaming Mode, KDE Plasma, and HHD; plus NixOS patterns for automatic updates every 3 days and automatic cleanup every Wednesday. Device target: `rogbee`. Research only.

Existing flake context at `/home/john/dev/nix` (checked live): branch `master`, HEAD `102cc88` (2027-01-01). `flake.nix` already declares `nixosConfigurations.Orion` and `nixosConfigurations.Voyager`, tracks `github:NixOS/nixpkgs/nixos-unstable`, and has no Jovian, nixos-hardware, CachyOS-kernel, or chaotic inputs. `modules/kde/default.nix` already enables Plasma 6 with `environment.plasma6.excludePackages` and `programs.kde-pim.enable = false`. `modules/system/desktop.nix` already sets `services.flatpak.enable = true`. `modules/system/nix-ld.nix` already sets `programs.appimage.enable` and `binfmt`. `modules/system/base.nix` already sets `programs.nh.enable = true` and does not set `system.autoUpgrade` or `nix.gc`.

## Which public configs actually run Jovian + Plasma + HHD on ROG Ally?

### Takeaway
The only public ROG Ally config found that actually combines Jovian Gaming Mode, Plasma 6, and HHD is `bayazidbh/nixos-configuration` (`bbh-ally-nixos`). `unlsycn/flakes` runs Jovian + HHD on a ROG Ally host named `rogue`, but its current handheld module uses GNOME, not Plasma. Other Ally/Legion configs use Plasma with InputPlumber instead of HHD.

### Cited Findings
- `bayazidbh/nixos-configuration` `bbh-ally-nixos/configuration.nix` enables `services.desktopManager.plasma6.enable = true`, `jovian.steam.enable/autoStart`, `jovian.steam.desktopSession = "plasma"`, and `services.handheld-daemon` with UI and adjustor. Hostname is `bbh-ally-nixos`. User is `fenglengshun`. — [configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- The same config disables SDDM because “cannot use with jovian gamescope session”, sets `services.displayManager.defaultSession = "gamescope-wayland"`, and autologins the Steam user. — [configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- Jovian docs say `jovian.steam.autoStart` cannot be combined with traditional display managers, and the Plasma 6 desktop-switch snippet is `services.desktopManager.plasma6.enable = true` plus `jovian.steam.desktopSession = "plasma"`. — [Steam | Jovian-NixOS](https://jovian-experiments.github.io/Jovian-NixOS/steam.html)
- On 2025-12-18, bayazidbh reported that Jovian Game Mode plus HHD worked after forcing `services.inputplumber.enable = lib.mkForce false`, because Jovian’s `steam.nix` enables InputPlumber. Remaining Desktop Mode Steam input crashes were attributed to extest/SteamInput. — [hhd issue #267](https://github.com/hhd-dev/hhd/issues/267)
- Current `bbh-ally-nixos/configuration.nix` still contains `services.inputplumber.enable = lib.mkForce false; # use 'lib.mkForce false;' in case of Jovian` and `programs.steam.extest.enable = false`. — [configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- Current Jovian `development` `modules/steam/steam.nix` still sets `services.inputplumber.enable = true` and `package = pkgs.jovianPackages.inputplumber` whenever `jovian.steam.enable` is true. — [steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- bayazidbh’s README lists remaining issues: Steam Desktop Mode cannot handle ROG Ally controller input and crashes on non-K&M buttons; HHD conflicts with SteamOS Manager; Game Mode can blank-screen depending on USB devices; Desktop Mode performance is uneven. The author says Game Mode itself works and recommends SteamOS/CachyOS/Bazzite if the user wants more than NixOS system management plus Game Mode. — [bbh-ally-nixos/README.md](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)
- Repo `bayazidbh/nixos-configuration` last push: 2026-01-18. Locked Jovian rev `3e0747d31474cdb182801518e39511eed2c84c91` is dated 2026-01-08. — [GitHub repo API](https://api.github.com/repos/bayazidbh/nixos-configuration); [flake.lock](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.lock)
- `unlsycn/flakes` host `system/hosts/x86_64-linux/rogue/default.nix` sets `handheld.enable = true`, `handheld.hhd.enable = true`, `jovian.devices.ally-z1e.enable = true`, and `services.asusd.enable = true`. Last repo push: 2027-01-01. — [rogue/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/hosts/x86_64-linux/rogue/default.nix); [GitHub repo API](https://api.github.com/repos/unlsycn/flakes)
- Current unlsycn `system/modules/handheld/default.nix` enables GNOME (`services.desktopManager.gnome.enable = true`) when `handheld.enable` is true. When `handheld.hhd.enable` is true it enables HHD with UI and adjustor, and forces off InputPlumber, PowerStation, and TuneD. — [handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix)
- Current unlsycn `system/modules/handheld/jovian.nix` sets `jovian.steam.desktopSession = "gnome"`, enables decky-loader, and imports `inputs.jovian-nixos.nixosModules.default`. — [handheld/jovian.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/jovian.nix)
- A December 2025 snapshot of unlsycn’s Ally Jovian file also used `desktopSession = "gnome"`, not Plasma. — [jovian.nix @ fab12af](https://raw.githubusercontent.com/unlsycn/flakes/fab12af404de1b52d144a5bbc215ea9014a9a779/system/hosts/x86_64-linux/rogue/jovian.nix)
- Upstream Jovian `development` device modules currently import only `steamdeck` and `steammachine`. unlsycn’s Jovian fork still imports `rog-ally-z1e`. — [upstream devices/default.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/devices/default.nix); [unlsycn fork devices/default.nix](https://raw.githubusercontent.com/unlsycn/Jovian-NixOS/development/modules/devices/default.nix)
- `xDarkHeroHDYTz/nixos-conf` host `ally` is ROG Ally X RC72LA with Plasma 6 and a custom `services.steam-session` Gaming/Desktop switcher. It enables InputPlumber and PowerStation and sets `services.handheld-daemon.enable = lib.mkForce false`. Last push: 2026-12-29. It does not import Jovian. — [hosts/ally/configuration.nix](https://raw.githubusercontent.com/xdarkherohdytz/nixos-conf/main/hosts/ally/configuration.nix); [flake.nix](https://raw.githubusercontent.com/xdarkherohdytz/nixos-conf/main/flake.nix); [GitHub repo API](https://api.github.com/repos/xdarkherohdytz/nixos-conf)
- `hjcoggan/hjc-legion-nix` is Legion Go S, not Ally. It uses Jovian + Plasma 6 (`desktopSession = "plasma"`) and InputPlumber, not HHD. Created 2026-09-30. — [flake.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/flake.nix); [desktop.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/desktop.nix); [gaming.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/gaming.nix); [hardware.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/hardware.nix)
- HHD upstream currently says: “It is not recommended to run Handheld Daemon on nix. Lots of people have tried, but around 20% of its functionality silently breaks.” The same README lists ROG Ally and Ally X as supported devices. — [hhd readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/master/readme.md)
- nixpkgs `services.handheld-daemon` currently exposes `enable`, `user`, `ui.enable`, `adjustor.enable`, and `adjustor.loadAcpiCallModule`. Adjustor is part of the `hhd` package. — [handheld-daemon.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)

### Inferences
- For the requested stack (Jovian + Plasma + HHD on Ally), bayazidbh is the primary working reference. unlsycn is the better current Ally+Jovian+HHD reference for input/power conflict handling, but not for Plasma.
- Any HHD-based Jovian config still needs `services.inputplumber.enable = lib.mkForce false`, because current Jovian Steam support still enables InputPlumber.
- A 2026-01 bayazidbh tree is useful as a pattern source, but it is not a current pin set. Jovian, nixpkgs, and kernel flakes have moved since then.
- Desktop Mode controller/touch on Plasma remains a known weak point even in the best public Ally config.

### Gaps
- No second public Ally config was found that currently runs Jovian + Plasma + HHD together.
- No public confirmation was found that bayazidbh’s January 2026 config still boots and switches sessions on current nixos-unstable / current Jovian.
- appsforartists Legion Go work is from 2023–2024 and was not treated as a current Plasma+HHD reference.

## What flakes do they pull in (Jovian, HHD overlay, CachyOS kernel, chaotic, etc.)?

### Takeaway
The Ally configs that actually use HHD pull Jovian plus, when they want handheld kernel patches, a CachyOS kernel source. HHD itself comes from nixpkgs `services.handheld-daemon`; no separate HHD overlay flake appeared in the working configs. Chaotic-Nyx was used earlier, then dropped by bayazidbh in December 2025; as of 2027-01-01 Chaotic’s README says the project is back and still publishes CachyOS kernels and a Jovian cache.

### Cited Findings
- bayazidbh `bbh-ally-nixos/flake.nix` inputs: `nixpkgs` (`nixos-unstable`), `jovian` (`github:Jovian-Experiments/Jovian-NixOS`, `inputs.nixpkgs.follows = "nixpkgs"`), `nixos-hardware` (`master`), `nix-cachyos-kernel` (`github:xddxdd/nix-cachyos-kernel/release`), and `aagl`. Modules import `jovian.nixosModules.default` and `nixos-hardware.nixosModules.asus-ally-rc71l`. Kernel is set with `nix-cachyos-kernel.overlays.pinned` and `pkgs.cachyosKernels.linuxPackages-cachyos-latest-zen4`. — [flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix)
- On 2025-12-18 bayazidbh wrote that the kernel was `cachyos-deckify` from nixos-cachyos-kernel. The current flake.nix uses `linuxPackages-cachyos-latest-zen4`, not deckify. The README says latest-zen4 was the least-bad Desktop Mode kernel, Jovian’s kernel failed to install for them, and the default NixOS kernel did not work with HHD. — [hhd issue #267](https://github.com/hhd-dev/hhd/issues/267); [flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix); [README.md](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)
- On 2025-12-06 bayazidbh first used Chaotic Nyx and `cachyos-gcc`. On 2025-12-13 they wrote “since chaotic-nyx shut down, I've switched to nix-cachyos-kernel”. — [hhd issue #267](https://github.com/hhd-dev/hhd/issues/267); [Jovian discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- Chaotic Nyx GitHub repo is not archived. Last push: 2027-01-01. README currently says “WE'RE BACK FROM THE DEAD”, documents `linuxPackages_cachyos`, and documents using Chaotic with Jovian by vendoring Jovian and following Chaotic’s Jovian pin. — [chaotic-cx/nyx](https://api.github.com/repos/chaotic-cx/nyx); [README.md](https://raw.githubusercontent.com/chaotic-cx/nyx/main/README.md)
- `xddxdd/nix-cachyos-kernel` publishes `linux-cachyos-deckify` and many other CachyOS variants. Docs say: use the `release` branch for cached kernels; do not override that flake’s nixpkgs; prefer `overlays.pinned` for cache hits. Binary cache docs currently list `https://cache.lantian.pub/lantian`. bayazidbh’s configuration still lists the older substituter `https://attic.xuyh0120.win/lantian`. Repo last push: 2026-12-31. — [README.md](https://raw.githubusercontent.com/xddxdd/nix-cachyos-kernel/release/README.md); [docs/kernel.md](https://raw.githubusercontent.com/xddxdd/nix-cachyos-kernel/release/docs/kernel.md); [docs/binary-cache.md](https://raw.githubusercontent.com/xddxdd/nix-cachyos-kernel/release/docs/binary-cache.md); [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- nixos-hardware `asus-ally-rc71l` imports common AMD CPU/pstate, AMD GPU, laptop, SSD, and ASUS battery modules, and defaults to `linuxPackages_latest` only if the current kernel is older than 6.5. — [asus/ally/rc71l/default.nix](https://raw.githubusercontent.com/NixOS/nixos-hardware/master/asus/ally/rc71l/default.nix)
- unlsycn `flake.nix` uses `jovian-nixos.url = "github:unlsycn/Jovian-NixOS"` with a comment `# TODO: follow nixpkgs`. That fork last push: 2026-10-08. unlsycn said in December 2025 that the fork “contains few patches and a trimmed kernel” and that gamepad input in Desktop Mode did not work, only touch. — [unlsycn flake.nix](https://raw.githubusercontent.com/unlsycn/flakes/master/flake.nix); [unlsycn/Jovian-NixOS API](https://api.github.com/repos/unlsycn/Jovian-NixOS); [discussion #530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- Official Jovian flake default branch is `development`. Inputs are only `nixpkgs` (`nixos-unstable`) and `nix-github-actions`. Getting Started says only the unstable channel is supported. Last push: 2026-12-23. Stars: 1067. — [Jovian flake.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/flake.nix); [Getting Started](https://jovian-experiments.github.io/Jovian-NixOS/getting-started.html); [GitHub repo API](https://api.github.com/repos/Jovian-Experiments/Jovian-NixOS)
- hjcoggan Legion Go S flake inputs are only nixpkgs unstable and upstream Jovian with `inputs.nixpkgs.follows = "nixpkgs"`. Kernel is `pkgs.linuxPackages_latest`. — [hjc-legion-nix flake.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/flake.nix); [hardware.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/hardware.nix)
- xDarkHeroHDYTz Ally X flake still has `chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable"` and imports `inputs.chaotic.nixosModules.default`. The Ally host uses `pkgs.linuxPackages_cachyos.acpi_call`. — [flake.nix](https://raw.githubusercontent.com/xdarkherohdytz/nixos-conf/main/flake.nix); [hosts/ally/configuration.nix](https://raw.githubusercontent.com/xdarkherohdytz/nixos-conf/main/hosts/ally/configuration.nix)
- An older HHD README snapshot said Handheld Daemon core and overlay were on nixpkgs unstable, with no TDP, and showed `services.handheld-daemon = { enable = true; user = "..."; ui.enable = true; };`. Current nixpkgs module includes adjustor/TDP options. — [hhd readme @ 13e3b8a8](https://github.com/hhd-dev/hhd/blob/13e3b8a8/readme.md); [handheld-daemon.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)

### Inferences
- Required extra flake for the requested Gaming Mode stack: Jovian-NixOS. HHD does not need its own flake on current nixpkgs.
- Strongly indicated extra inputs for Ally hardware: `nixos-hardware` `asus-ally-rc71l`, and a CachyOS kernel flake if the stock/latest NixOS kernel still fails HHD button input as bayazidbh reported.
- Chaotic is optional again in 2027, and is one way to get cached CachyOS kernels plus cached Jovian packages. It is not required if Jovian is taken upstream and the kernel comes from nix-cachyos-kernel or nixpkgs.
- unlsycn’s personal Jovian fork is not a good default input: it is behind upstream, does not follow nixpkgs, and its Ally device module is fork-specific.

### Gaps
- No current public Ally report was found confirming whether nixpkgs `linuxPackages_latest` now works with HHD button input.
- Current nix-cachyos-kernel docs and bayazidbh’s substituter URL disagree; the live cache URL should be taken from current nix-cachyos-kernel docs, not the January 2026 Ally config.
- Chaotic’s current deckify/Ally kernel offering was not inspected package-by-package.

## Is a separate flake justified because of extra inputs/kernel caches?

### Takeaway
A separate flake is not required just to add Jovian and HHD. Extra inputs and a kernel cache can live on one host inside the existing multi-host flake, which is what unlsycn and xDarkHeroHDYTz already do. A dedicated flake is justified only if the Ally kernel overlay, extra substituters, or Jovian pin should stay isolated from Orion/Voyager.

### Cited Findings
- The existing `/home/john/dev/nix/flake.nix` already builds multiple `nixosConfigurations` from one flake and already isolates some inputs: `autolith` keeps its own nixpkgs because `symbolics.cachix.org` is built against it; `svin-nvim` keeps its own nixpkgs. — local `flake.nix`
- unlsycn keeps the Ally host `rogue` inside a large multi-host flake that also has desktop, server, and other modules. — [unlsycn flake.nix](https://raw.githubusercontent.com/unlsycn/flakes/master/flake.nix); [outputs/nixos.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/outputs/nixos.nix); [rogue/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/hosts/x86_64-linux/rogue/default.nix)
- xDarkHeroHDYTz keeps Ally X as one host beside a PC and a laptop in the same flake, with Chaotic imported for all hosts. — [flake.nix](https://raw.githubusercontent.com/xdarkherohdytz/nixos-conf/main/flake.nix); [repo README via GitHub](https://github.com/xdarkherohdytz/nixos-conf)
- bayazidbh’s Ally config is a dedicated flake under `bbh-ally-nixos/`, separate from `bbh-server-nixos`. — [repo contents](https://api.github.com/repos/bayazidbh/nixos-configuration/contents/); [Ally flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix)
- nix-cachyos-kernel docs say the `pinned` overlay uses that flake’s own nixpkgs revision so the kernel cache hits, and warn not to override its nixpkgs input. — [docs/kernel.md](https://raw.githubusercontent.com/xddxdd/nix-cachyos-kernel/release/docs/kernel.md)
- Chaotic docs say not to add `inputs.nixpkgs.follows` to chaotic if cache hits matter, and that Jovian should be taken from `chaotic.vendored.jovian` when using Chaotic’s Jovian cache. — [chaotic README](https://raw.githubusercontent.com/chaotic-cx/nyx/main/README.md)
- Jovian itself can follow the consumer nixpkgs; bayazidbh and hjcoggan both do that. — [bayazidbh flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix); [hjcoggan flake.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/flake.nix)
- Existing flake already tracks nixos-unstable, which Jovian requires. — local `flake.nix`; [Jovian Getting Started](https://jovian-experiments.github.io/Jovian-NixOS/getting-started.html)

### Inferences
- Add `rogbee` as another `nixosConfigurations` host in `/home/john/dev/nix` unless the user wants the handheld’s kernel cache and extra substituters kept out of the desktop lockfile.
- If a CachyOS kernel is used, apply the kernel overlay only in the `rogbee` module list, and do not make that kernel flake follow the desktop nixpkgs pin.
- Jovian can follow the existing nixos-unstable pin. That does not by itself force a second flake.
- A dedicated flake would mainly buy isolation and a smaller Ally lockfile, at the cost of duplicating Home Manager / user / Plasma conventions already in this repo.
- Orion currently comments out NixOS modules because that machine is a Fedora install; Voyager still imports NixOS KDE/system modules. Adding `rogbee` does not require turning Orion back into NixOS.

### Gaps
- No measurement was made of how much a Jovian + CachyOS kernel input would enlarge this flake’s lock or evaluation time.
- Whether the user wants `rogbee` to share Home Manager modules with Orion/Voyager was not specified beyond “generally minimal”.

## How do people implement `system.autoUpgrade` every 3 days and `nix.gc` / nh clean on Wednesday?

### Takeaway
`system.autoUpgrade.dates` and `nix.gc.dates` / `programs.nh.clean.dates` are systemd calendar strings. Wednesday cleanup is a direct `Wed` calendar. “Every 3 days” is not a true systemd interval; the usual calendar approximation is `*-*-1/3`, which stays 3 days apart inside a month and slips at month boundaries. On a flake host, `nixos-rebuild --upgrade` does not update `flake.lock`; a real automatic update also needs `nix flake update` or an already-updated remote flake.

### Cited Findings
- `system.autoUpgrade.dates` is a `systemd.time(7)` string, default `"04:40"`. The timer is `nixos-upgrade.timer`. `persistent` defaults to true, so a missed run fires when the timer comes back. — [auto-upgrade.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/tasks/auto-upgrade.nix)
- For flakes, the auto-upgrade module sets flags `--refresh` and `--flake ${cfg.flake}`. `system.autoUpgrade.flake` example is a flake URI. Channel and flake cannot both be set. — [auto-upgrade.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/tasks/auto-upgrade.nix)
- NixOS wiki flake example:

```nix
system.autoUpgrade = {
  enable = true;
  flake = "/path/to/flake";
  flags = [
    "--print-build-logs"
    "--commit-lock-file"
  ];
  dates = "02:00";
  randomizedDelaySec = "45min";
};
```

  The wiki also says `--update-input nixpkgs` was previously recommended and is now deprecated, and that a user-owned flake directory needs a git `safe.directory` entry because `nixos-upgrade` runs as root. Wiki page date: 2026-12-13. — [Automatic system upgrades](https://wiki.nixos.org/wiki/Automatic_system_upgrades)
- Discourse consensus: `nixos-rebuild --upgrade` updates channels and does not update a flake lock; flake upgrades need `nix flake update` first. — [Is `--upgrade` pointless with flakes?](https://discourse.nixos.org/t/is-upgrade-pointless-when-using-nixos-rebuild-with-flakes/27574); [Understanding versions & update](https://discourse.nixos.org/t/understanding-versions-update/62144)
- A 2026 Discourse pattern runs a `flake-update` oneshot (`nix flake update --flake <dir>`), then makes `nixos-upgrade` require/after that service, with `system.autoUpgrade.flake` pointing at the same directory. — [How to automatically update flakes](https://discourse.nixos.org/t/how-to-automatically-update-flakes/72426)
- systemd `OnCalendar` is calendar-based. `*-*-1/3` means day 1 and every 3rd day after that in the month. A true rolling interval uses timer spans such as `OnUnitActiveSec=`, which is not what `system.autoUpgrade.dates` exposes. — [systemd.time](https://www.freedesktop.org/software/systemd/man/latest/systemd.time.html); [Unix.SE every 2 days](https://unix.stackexchange.com/questions/629373/how-to-make-a-systemd-timer-that-runs-every-2-days)
- Live check on this machine, timezone EET, from 2027-01-01: `systemd-analyze calendar --iterations=12 "*-*-1/3 04:40"` next fired 2027-01-04, 07, 10, 13, 16, 19, 22, 25, 28, 31, then 2027-02-01 and 2027-02-04. The Jan 31 → Feb 1 gap is 1 day.
- `nix.gc.dates` accepts a systemd calendar string or list, default `[ "03:15" ]`. Automatic GC runs `nix-collect-garbage` with `nix.gc.options`. Persistent defaults to true. — [nix-gc.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/misc/nix-gc.nix)
- NixOS wiki GC example: `nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 30d"; };`. Wiki also says automatic upgrades need automatic GC to avoid filling `/boot` and `/`. — [Storage optimization](https://wiki.nixos.org/wiki/Storage_optimization); [Automatic system upgrades](https://wiki.nixos.org/wiki/Automatic_system_upgrades)
- `programs.nh.clean.dates` defaults to `"weekly"` and is passed to the `nh-clean` timer. The service runs `nh clean all` plus `extraArgs`. nixpkgs warns if both `programs.nh.clean.enable` and `nix.gc.automatic` are enabled. — [nh.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/programs/nh.nix)
- nh maintainer NotAShelf, 2026-05-07: do not enable both; `nh clean all` is a superset of store GC; schedule with `programs.nh.clean.dates`. — [nh discussion #640](https://github.com/nix-community/nh/discussions/640)
- systemd weekday names may be `Wed` or `Wednesday`. Live check: `Wed` normalizes to `Wed *-*-* 00:00:00`; `Wed 03:15` normalizes to `Wed *-*-* 03:15:00`. Next Wednesday from 2027-01-01 is 2027-01-06. — [systemd.time](https://www.freedesktop.org/software/systemd/man/latest/systemd.time.html)
- bayazidbh Ally config uses weekly, not 3-day, maintenance:

```nix
system.autoUpgrade = {
  enable = true;
  dates = "Sat";
  allowReboot = true;
  rebootWindow = {
    lower = "02:00";
    upper = "05:00";
  };
};
nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 30d";
};
```

  That flake’s autoUpgrade block does not set `system.autoUpgrade.flake`. — [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- Existing repo already enables `programs.nh` and weekly `nix.optimise`; it does not currently enable `nix.gc` or `system.autoUpgrade`. — local `modules/system/base.nix`

### Inferences
- Practical 3-day upgrade snippet for this flake host:

```nix
system.autoUpgrade = {
  enable = true;
  flake = "/path/to/nix#rogbee";
  dates = "*-*-1/3 04:40";
  randomizedDelaySec = "45min";
  allowReboot = false;
};
```

- Because this repo is a flake, pair that timer with a preceding `nix flake update` oneshot, or accept that autoUpgrade will rebuild the currently locked inputs only.
- Wednesday cleanup, matching the user’s existing `nh` enablement and avoiding the nixpkgs warning:

```nix
programs.nh.clean = {
  enable = true;
  dates = "Wed 03:15";
  extraArgs = "--keep-since 7d --keep 3";
};
```

- Equivalent `nix.gc` form if nh clean is not used:

```nix
nix.gc = {
  automatic = true;
  dates = "Wed 03:15";
  options = "--delete-older-than 30d";
};
```

- `dates = "weekly"` is Monday midnight, not Wednesday.
- A handheld that is often off will catch up missed upgrade/GC runs because both timers default to `Persistent = true`.
- `allowReboot` is optional. Kernel updates will not take effect until reboot if it stays false.

### Gaps
- No public NixOS config was found that literally sets `system.autoUpgrade.dates` to a 3-day calendar.
- No public config was found that sets GC or nh clean specifically to Wednesday; Wednesday is just a valid systemd weekday.
- Current `nixos-rebuild-ng` source path was not fetched successfully; the “`--upgrade` does not update flakes” conclusion rests on Discourse and the wiki, not a fresh read of the rebuild binary.
- Exact on-device flake path for `rogbee` is unknown.

## Minimal Plasma on NixOS: `services.desktopManager.plasma6.enable` plus excludes?

### Takeaway
Yes. Current NixOS Plasma 6 is enabled with `services.desktopManager.plasma6.enable = true`. Optional apps are removed with `environment.plasma6.excludePackages`, and Akonadi is skipped with `programs.kde-pim.enable = false`. On a Jovian autostart handheld, a traditional display manager must stay off.

### Cited Findings
- NixOS wiki KDE install snippet enables Plasma 6 and, by default on current wiki text, `services.displayManager.plasma-login-manager.enable = true`. Wiki date: 2026-12-17. — [KDE wiki](https://wiki.nixos.org/wiki/KDE)
- Wiki exclude example:

```nix
environment.plasma6.excludePackages = with pkgs.kdePackages; [
  plasma-browser-integration
  konsole
  elisa
];
programs.kde-pim.enable = false; # don't also install Akonadi and its dependants
```

  — [KDE wiki](https://wiki.nixos.org/wiki/KDE)
- Discourse minimal Wayland-only Plasma also excludes `oxygen`, `elisa`, and `kwin-x11`. — [Minimal KDE Plasma Wayland-only install](https://discourse.nixos.org/t/minimal-kde-plasma-wayland-only-install/62449)
- Existing repo already uses this pattern: Plasma 6 on, `programs.kde-pim.enable = false`, excludes `elisa` and `oxygen-icons`, and currently uses plasma-login-manager. — local `modules/kde/default.nix`
- Jovian docs: traditional display managers cannot be enabled together with `jovian.steam.autoStart`. Returning from Desktop Mode is logout/exit from the desktop. — [Steam | Jovian-NixOS](https://jovian-experiments.github.io/Jovian-NixOS/steam.html); [Configuration | Jovian-NixOS](https://jovian-experiments.github.io/Jovian-NixOS/configuration.html)
- bayazidbh therefore sets `services.displayManager.sddm.enable = false` and uses Jovian autostart plus `desktopSession = "plasma"`. — [configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- hjcoggan enables Plasma 6 for Desktop Mode and still uses Jovian `desktopSession = "plasma"`. — [desktop.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/desktop.nix); [gaming.nix](https://raw.githubusercontent.com/hjcoggan/hjc-legion-nix/main/modules/gaming.nix)

### Inferences
- Minimal Plasma for `rogbee` is `services.desktopManager.plasma6.enable = true`, a short `environment.plasma6.excludePackages` list, and `programs.kde-pim.enable = false`.
- Do not reuse the desktop hosts’ plasma-login-manager/SDDM enablement on `rogbee` if Jovian autostart is used.
- The existing `modules/kde` module is a starting point, but it currently enables plasma-login-manager and extra apps (`plasma-vault`, `krecorder`, `qrca`) that a minimal handheld may not want.

### Gaps
- The current nixpkgs Plasma 6 module’s full default package list was not enumerated, so a complete “minimal exclude” list is not sourced here.
- Whether `rogbee` should keep Discover for Flatpak GUI installs was not specified.

## Flatpak and AppImage support on NixOS: standard options

### Takeaway
Flatpak support is `services.flatpak.enable = true`, which current nixpkgs asserts requires `xdg.portal.enable`. AppImage support is `programs.appimage.enable = true` plus `programs.appimage.binfmt = true` so `.AppImage` files run through `appimage-run`. Both are already used in this repo.

### Cited Findings
- Current nixpkgs Flatpak module options are only `services.flatpak.enable` and `services.flatpak.package`. Enabling Flatpak asserts `config.xdg.portal.enable == true`, installs `flatpak` and `fuse3`, and exports Flatpak profile paths. — [flatpak.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/desktops/flatpak.nix)
- NixOS wiki: imperative Flatpak is just `services.flatpak.enable = true`. Declarative package lists need an extra module such as nix-flatpak. Flathub is added automatically by nix-flatpak; without that module, remotes are added with `flatpak remote-add`. — [Flatpak wiki](https://wiki.nixos.org/wiki/Flatpak)
- Current nixpkgs AppImage module options: `programs.appimage.enable`, `programs.appimage.binfmt`, `programs.appimage.package`. Enabling it installs `appimage-run` and `programs.fuse`. `binfmt` registers AppImage type 1 and type 2 magic to `appimage-run`. — [appimage.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/programs/appimage.nix)
- AppImage wiki snippet:

```nix
programs.appimage = {
  enable = true;
  binfmt = true;
};
```

  — [AppImage wiki](https://wiki.nixos.org/wiki/Appimage)
- bayazidbh Ally config uses `services.flatpak.enable = true`, `xdg.portal.enable = true`, and `programs.appimage = { enable = true; binfmt = true; };`. — [configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- Existing repo already enables Flatpak in `modules/system/desktop.nix` and AppImage+binfmt in `modules/system/nix-ld.nix`, with extra `appimage-run` packages for a specific AppImage. — local modules

### Inferences
- `rogbee` can reuse the existing Flatpak and AppImage options. No extra flake is required for basic support.
- Declarative Flatpak package management would add `nix-flatpak`; the user asked for Flatpak support, not a declared app list.
- Plasma’s portal stack usually covers the Flatpak portal assertion; bayazidbh still set `xdg.portal.enable = true` explicitly.

### Gaps
- Whether Plasma 6 on current nixpkgs already sets `xdg.portal.enable` was not re-checked in the Plasma module source.
- No handheld-specific Flatpak/AppImage bugs were researched.

## Recommendation for the report writer

### Takeaway
Add `rogbee` to the existing `/home/john/dev/nix` flake unless kernel-cache isolation is a hard requirement. Use bayazidbh for the Jovian+Plasma+HHD option set, unlsycn for current Ally HHD conflict handling, and official Jovian/nixpkgs docs for Plasma switching, Flatpak, AppImage, and timers.

### Cited Findings
- Best Jovian+Plasma+HHD Ally reference: [bayazidbh/nixos-configuration/bbh-ally-nixos](https://github.com/bayazidbh/nixos-configuration/tree/main/bbh-ally-nixos)
- Best current Ally Jovian+HHD reference, GNOME desktop: [unlsycn/flakes rogue](https://github.com/unlsycn/flakes/tree/main/system/hosts/x86_64-linux/rogue)
- Official Gaming Mode + Plasma switch: [Jovian Steam docs](https://jovian-experiments.github.io/Jovian-NixOS/steam.html)
- Nearby but different stacks: [xDarkHeroHDYTz Ally X, Plasma, InputPlumber, no HHD, no Jovian](https://github.com/xdarkherohdytz/nixos-conf); [hjcoggan Legion Go S, Jovian+Plasma, InputPlumber](https://github.com/hjcoggan/hjc-legion-nix)

### Inferences
- Required extra flake: `github:Jovian-Experiments/Jovian-NixOS` (default branch `development`).
- Likely extra flakes: `github:NixOS/nixos-hardware` and either `github:xddxdd/nix-cachyos-kernel/release` or Chaotic Nyx if a CachyOS kernel is needed.
- HHD overlay flake: not required on current nixpkgs.
- Separate flake: optional isolation, not a technical requirement.
- Update/cleanup snippets: see the maintenance section above.

### Gaps
- Hardware revision of the user’s Ally (RC71L vs Ally X RC72LA) was not specified; nixos-hardware currently exposes `asus-ally-rc71l`.
- Username for `jovian.steam.user` and `services.handheld-daemon.user` was not specified; existing hosts use `john`.
