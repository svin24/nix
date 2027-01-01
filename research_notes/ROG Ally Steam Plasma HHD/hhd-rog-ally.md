# HHD on NixOS for original ROG Ally Z1 Extreme (Jovian + KDE Plasma)

Research date: 2027-01-01. Target device: original ROG Ally Z1 Extreme (`ROG Ally RC71L`), hostname `rogbee`. Research only; no user config was written.

Primary working community configs:
- https://github.com/bayazidbh/nixos-configuration/tree/main/bbh-ally-nixos (Plasma + Jovian + HHD; last author update 2026-02-07)
- https://github.com/unlsycn/flakes (rogue host; GNOME + Jovian fork + HHD)

## Current nixpkgs `services.handheld-daemon` options, including UI and TDP/adjustor

### Takeaway
Current nixpkgs ships HHD 4.1.12 with UI and a bundled adjustor/TDP plugin. UI is on by default when HHD is enabled; TDP is opt-in via `adjustor.enable`. As of 2027-01-01, `nixpkgs/master` renamed the package to `hhd`, while `nixos-unstable` still defaults the module package to `handheld-daemon`.

### Cited Findings
- Module options on `nixpkgs/master` (fetched 2027-01-01): `enable`, `package` (`mkPackageOption pkgs "hhd"`), `ui.enable`, `ui.package` (`handheld-daemon-ui`), `adjustor.enable`, `adjustor.loadAcpiCallModule`, and `user`. — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- Same module on `nixos-unstable` still uses `mkPackageOption pkgs "handheld-daemon"`. — [nixpkgs handheld-daemon.nix nixos-unstable](https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-unstable/nixos/modules/services/hardware/handheld-daemon.nix)
- When HHD is enabled, the module sets `ui.enable = mkDefault true` and `adjustor.loadAcpiCallModule = mkDefault cfg.adjustor.enable`. `adjustor.enable` itself is an `mkEnableOption`, so TDP stays off unless set. — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- If `adjustor.enable` is false, the systemd unit sets `HHD_ADJ_DISABLE = "1"`. If true, that env var is not set, so adjustor plugins load. — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix); HHD skips adjustor when `HHD_ADJ_DISABLE` is set — [hhd v4.1.12 adjustor/hhd.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/adjustor/hhd.py)
- `adjustor.package` was removed: "Adjustor is now part of handheld-daemon package, so it can't be overriden". — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- Package `hhd` 4.1.12 builds from `hhd-dev/hhd` tag `v4.1.12`, patches `src/adjustor/core/acpi.py`, and `pythonImportsCheck` includes both `hhd` and `adjustor`. It installs `83-hhd.rules` and `83-hhd.hwdb`. — [nixpkgs hhd package.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/pkgs/by-name/hh/hhd/package.nix)
- PyPI latest is `hhd` 4.1.12, uploaded 2026-07-10. — [PyPI hhd](https://pypi.org/project/hhd/)
- UI package is `handheld-daemon-ui` 3.4.2, an AppImage wrapper renamed to `hhd-ui`. — [nixpkgs handheld-daemon-ui package.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/pkgs/by-name/ha/handheld-daemon-ui/package.nix)
- PR #607314 renamed `handheld-daemon` to `hhd` and was merged 2027-01-01 01:56 UTC. Alias: `handheld-daemon = warnAlias "handheld-daemon has been renamed to 'hhd'"`. Separate alias: `adjustor` throws because it is part of the HHD package (added 2025-11-16). — [nixpkgs PR 607314](https://github.com/NixOS/nixpkgs/pull/607314); [nixpkgs aliases.nix](https://github.com/NixOS/nixpkgs/blob/master/pkgs/top-level/aliases.nix)
- Module installs the HHD package into `environment.systemPackages`, `services.udev.packages`, and `systemd.packages`. With UI enabled it also puts `hhd-ui` and `lsof` on the service PATH. Service runs `${hhd} --user ${cfg.user}` with `Nice = "-12"`. — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- Upstream HHD 4.1.12 README NixOS snippet enables core + UI only, no TDP flags:
```nix
  services.handheld-daemon = {
    enable = true;
    user = "<your-user>";
    ui.enable = true;
  };
```
— [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md); [PyPI hhd](https://pypi.org/project/hhd/)
- Current master README dropped the NixOS install section and says: "It is not recommended to run Handheld Daemon on nix. Lots of people have tried, but around 20% of its functionality silently breaks." It also says closer kernel/gamescope integration means a freefloating mainline kernel will increasingly break devices. — [hhd master readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/master/readme.md)
- Working Ally configs enable TDP explicitly:
```nix
services.handheld-daemon = {
  enable = true;
  user = "fenglengshun";
  ui.enable = true;
  adjustor.enable = true;
  adjustor.loadAcpiCallModule = true;
};
```
— [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- unlsycn handheld module:
```nix
services.handheld-daemon = {
  enable = true;
  inherit user;
  ui.enable = true;
  adjustor = {
    enable = true;
    loadAcpiCallModule = true;
  };
};
```
— [unlsycn handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix)

### Inferences
- A current NixOS config that wants Ally TDP must set `adjustor.enable = true`. Enabling only `services.handheld-daemon.enable` leaves TDP disabled via `HHD_ADJ_DISABLE`.
- On a pin of `nixos-unstable` from before 2027-01-01, `pkgs.handheld-daemon` is the module default. On current master, prefer `pkgs.hhd`; `handheld-daemon` remains a warned alias.
- The 4.1.12 README NixOS snippet is stale relative to the nixpkgs module, which now exposes adjustor.

### Gaps
- No nixpkgs changelog was found that dates when adjustor was first bundled into the NixOS HHD package. The 2025-11-16 `adjustor` alias is the closest dated packaging evidence.
- No Hydra/eval of the 2027-01-01 rename against a locked `nixos-unstable` pin was performed.

## Does nixpkgs HHD support TDP on Ally, or is TDP missing as the upstream README says?

### Takeaway
The 4.1.12 README still says nixpkgs HHD is "core and overlay, no TDP", but current nixpkgs packages adjustor inside `hhd` 4.1.12 and exposes `adjustor.enable`. Ally TDP in that code uses `asus-wmi` sysfs, not `acpi_call`. No 2026–2027 primary report was found confirming Ally TDP actually works on NixOS with this package.

### Cited Findings
- HHD 4.1.12 README: "Handheld Daemon (core and overlay, no TDP) is on `nixpkgs` in the `unstable` channel." Same text is on PyPI for 4.1.12 (2026-07-10). — [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md); [PyPI hhd](https://pypi.org/project/hhd/)
- Current nixpkgs HHD package imports `adjustor` and patches adjustor ACPI helpers. — [nixpkgs hhd package.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/pkgs/by-name/hh/hhd/package.nix)
- Current nixpkgs module option text: `adjustor.enable` is "Handheld Daemon TDP control plugin". — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- Adjustor v4 is included with Handheld Daemon; the standalone adjustor repo is archived. — [PyPI adjustor](https://pypi.org/project/adjustor/)
- HHD 4.1.12 adjustor matches DMI `ROG Ally RC71L` to `ALLY_DATA`: quiet 10 W, balanced 15 W, performance 30 W AC / 25 W DC, min 5 W, max 30 W, OC 50 W. — [hhd v4.1.12 adjustor/core/const.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/adjustor/core/const.py)
- Ally TDP writes:
  - `/sys/devices/platform/asus-nb-wmi/ppt_fppt`
  - `/sys/devices/platform/asus-nb-wmi/ppt_pl2_sppt`
  - `/sys/devices/platform/asus-nb-wmi/ppt_pl1_spl`
  - thermal policy `/sys/devices/platform/asus-nb-wmi/throttle_thermal_policy`
  - fan curves via hwmon name `asus_custom_fan_curve`
  — [hhd v4.1.12 adjustor/drivers/asus/__init__.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/adjustor/drivers/asus/__init__.py)
- For ASUS devices, adjustor autodetect sets `use_acpi_call = False`. `acpi_call` is required for Legion Go and generic SMU/ALIB paths. — [hhd v4.1.12 adjustor/hhd.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/adjustor/hhd.py)
- Older adjustor docs: "For the Allys, the asus-wmi kernel driver is used to set the tdp and manage the fan curves." `acpi_call` is listed for TDP on devices other than the Ally. — [adjustor README via KyleGospo/adjustor](https://github.com/KyleGospo/adjustor); [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md)
- nixpkgs still loads `acpi_call` whenever `adjustor.enable` is true, because `loadAcpiCallModule` defaults to `adjustor.enable`. The option text says acpi_call is "Required for TDP control by adjustor on most devices." — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- bayazidbh enables both `adjustor.enable` and `loadAcpiCallModule`, and also enables `services.asusd`. The same config disables PowerStation and TuneD. — [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- unlsycn enables adjustor + acpi_call, and forces off InputPlumber, PowerStation, and TuneD. — [unlsycn handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix)
- 2024 HHD issue #75: Ally TDP slider desync while `asusd` was setting EPP (`ThrottlePolicy setting EPP`). Maintainer comment: "asusd daemon is interfering." — [hhd issue 75](https://github.com/hhd-dev/hhd/issues/75)
- Jovian `jovian.steam` installs `steamos-manager` and enables InputPlumber "Required by steamos-manager". — [Jovian steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- bayazidbh README: "This uses HHD which has conflicts with SteamOS Manager." — [bayazidbh README](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)

### Inferences
- The README "no TDP" claim describes an older nixpkgs packaging state. Current nixpkgs can enable TDP, but that is not the same as a verified Ally TDP success report on NixOS in 2026–2027.
- On Ally, loading `acpi_call` is optional for HHD TDP if `asus-nb-wmi` PPT nodes exist. Community configs still load it.
- Running HHD adjustor together with `asusd`, PowerStation, TuneD, PPD, SteamOS Manager, or Decky TDP plugins is a documented conflict class. bayazidbh still enables `asusd` while using HHD TDP.

### Gaps
- No journal/sysfs evidence from a 2026–2027 NixOS Ally showing HHD TDP writes succeeding.
- No primary source was found stating whether current Jovian SteamOS Manager TDP controls work after InputPlumber is disabled.
- MCU/BIOS firmware version required for Ally TDP on current kernels was not verified on `rogbee`.

## Which kernel is required or recommended for Ally button input on NixOS? Stock, CachyOS deckify, Bazzite, Jovian kernel?

### Takeaway
For Ally + HHD button input on NixOS, the only recent first-hand reports say stock NixOS kernel failed and a CachyOS handheld-oriented kernel worked. CachyOS documents `linux-cachyos-deckify` as the handheld kernel. Upstream HHD 4.1.12 still recommends the Bazzite kernel. Jovian/Valve kernels are Steam Deck oriented; the one Ally Jovian fork report said Desktop Mode gamepad input did not work.

### Cited Findings
- bayazidbh, 2025-12-06, original Ally RC71L, NixOS 26.05 + Jovian + Plasma 6.5.3: "the normal kernel does not seem to work with HHD for button inputs". They were then on CachyOS GCC 6.18 from Chaotic Nyx, described as closest to Deckify. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- Same issue, 2025-12-18: kernel set to `cachyos-deckify` from `nixos-cachyos-kernel`. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- 2025-12-17: "since chaotic-nyx shut down, I've switched to nix-cachyos-kernel with the deckify kernel. Works well enough so far." — [Jovian discussion 530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- Later bayazidbh README: "default NixOS kernel (HHD didn't work)"; "Jovian's kernel (I failed installing it)"; they settled on `nix-cachyos-kernel` `latest-zen4` as "the least worst" for Desktop Mode performance issues. — [bayazidbh README](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)
- Current bayazidbh flake (main, fetched 2027-01-01) uses:
```nix
nixpkgs.overlays = [ nix-cachyos-kernel.overlays.pinned ];
boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-zen4;
```
and cache `https://attic.xuyh0120.win/lantian`. — [bayazidbh flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix); [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- `xddxdd/nix-cachyos-kernel` still provides `linux-cachyos-deckify` and `linuxPackages-cachyos-deckify`. Deckify LTO has no binary cache. Use the `release` branch and the pinned overlay; do not `follows` nixpkgs if the binary cache is required. — [nix-cachyos-kernel README](https://raw.githubusercontent.com/xddxdd/nix-cachyos-kernel/release/README.md)
- CachyOS wiki: `linux-cachyos-deckify` is "The default kernel for handhelds. It is not recommended and unsupported to use any other kernel on handhelds." BORE scheduler plus handheld patches. — [CachyOS kernel wiki](https://wiki.cachyos.org/features/kernel/)
- CachyOS package `linux-cachyos-deckify` 7.3.9-1 built 2026-12-17. Description: "Linux EEVDF + Cachy Sauce + Handheld Kernel". — [CachyOS deckify package](https://dashboard.cachyos.org/package/cachyos/x86_64/linux-cachyos-deckify)
- HHD 4.1.12 README: "For all devices, use the bazzite kernel for best support or Bazzite." Bazzite images contain kernel patches/quirks for supported handhelds. — [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md)
- Current master HHD README no longer names the Bazzite kernel in the fetched install text; it recommends Anatase and warns that mainline kernels increasingly break devices. — [hhd master readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/master/readme.md)
- `hhd-dev/kernel-bazzite` returned 404 on 2027-01-01. Bazzite patchwork still exists at `bazzite-org/patchwork` and historically carried Ally hid-asus patches. — [bazzite-org/patchwork](https://github.com/bazzite-org/patchwork); [Bazzite Ally N-Key patch commit](https://github.com/AugustDeer/bazzite-patchwork/commit/08b50c6b0b0940a304b481346cc187d489c6a751)
- Jovian packages `jovianPackages.linux` 7.3.9-valve2. Jovian docs say the modules set the kernel automatically. Valve kernel rationale historically: Steam Deck display/AMDGPU/power patches. — [Jovian packages](https://jovian-experiments.github.io/Jovian-NixOS/packages.html); [Jovian discussion 458](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/458); [Jovian discussion 306](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/306)
- unlsycn, 2025-12-13: their Jovian fork "contains few patches and a trimmed kernel (note that this is not the latest valve kernel...) which does not enable gamepad input to work on Desktop Mode, only touch input works." — [Jovian discussion 530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- unlsycn fork `unlsycn/Jovian-NixOS` adds `jovian.devices.ally-z1e`, which defaults `boot.kernelPackages` to `pkgs.linuxPackages_ally-z1e`, loads `hid_nintendo`/`hid_playstation`, and sets `amdgpu.gttsize=8128`. — [unlsycn ally-z1e kernel.nix](https://raw.githubusercontent.com/unlsycn/Jovian-NixOS/development/modules/devices/rog-ally-z1e/kernel.nix)
- Upstream Jovian `modules/devices` currently contains only `steamdeck` and `steammachine`, not Ally. — [Jovian devices listing](https://github.com/Jovian-Experiments/Jovian-NixOS/tree/development/modules/devices)
- nixos-hardware `asus-ally-rc71l` only imports AMD CPU/pstate, AMD GPU, laptop, SSD, battery, and bumps kernel to latest if older than 6.5. It does not select a handheld kernel or configure hid-asus. — [nixos-hardware rc71l](https://raw.githubusercontent.com/NixOS/nixos-hardware/master/asus/ally/rc71l/default.nix)
- Full hid-asus Ally gamepad series v20 was posted 2026-12-18 and was still a patch series, not described as merged. HID 7.4 pull (2026-10-21) included an Ally power-management fix, not the full gamepad driver. — [PATCH v20 Ally HID](https://lore-kernel.gnuweeb.org/linux-input/20261218141159.123734-1-denis.benato@linux.dev/); [HID pull for 7.4](https://lists.openwall.net/linux-kernel/2026/10/21/2561)
- Chaotic-Nyx was discontinued 2025-12-08 and later revived; site as of late 2026 lists CachyOS kernels 7.4.0 variants including default, bore, bmq, eevdf, lts, hardened, server, rc, rt-bore, and lto-znver4. The fetched package list did not include a deckify variant. — [Chaotic-Nyx site](https://www.nyx.chaotic.cx/); [Reddit: Chaotic nyx died](https://www.reddit.com/r/NixOS/comments/1phvy0c/chaotic_nyx_died/); [Chaotic-Nyx Telegram](https://t.me/s/chaotic_nyx)

### Inferences
- Practical NixOS recommendation for `rogbee` Ally buttons with HHD: CachyOS deckify from `github:xddxdd/nix-cachyos-kernel/release`, pinned overlay, attic cache. That matches the Dec 2025 working report and CachyOS handheld guidance.
- `linuxPackages-cachyos-latest-zen4` is what the later bayazidbh flake actually boots; it is a performance compromise, not the handheld-specific kernel.
- Stock NixOS and Jovian Valve kernels should be treated as unproven or failed for HHD Ally buttons until retested on 2026–2027 kernels.
- Mainline full Ally HID gamepad support was still in review on 2026-12-18, so a stock 7.3/7.4 kernel should not be assumed to replace handheld patchsets.

### Gaps
- No 2026–2027 retest of stock NixOS kernel + HHD on Ally was found. The "stock kernel fails" claim is from Dec 2025 / Feb 2026.
- No NixOS packaging of the Bazzite kernel was found.
- Whether current CachyOS deckify 7.3.9 still contains the Ally HID patches used in 2024–2025 was not verified from the CachyOS patch tree in this pass.
- Chaotic-Nyx revival date is reported around June 2026; exact current deckify availability on Nyx was not confirmed beyond absence from the fetched package table.

## Conflict between Jovian inputplumber and HHD. How do working configs disable inputplumber?

### Takeaway
`jovian.steam.enable` turns on nixpkgs `services.inputplumber` with Jovian's InputPlumber package. HHD and InputPlumber both grab Ally controllers. Working HHD configs force InputPlumber off with `lib.mkForce false`. There is no dedicated Jovian option to disable it.

### Cited Findings
- Jovian `modules/steam/steam.nix`:
```nix
# Required by steamos-manager
services.inputplumber = {
  enable = true;
  package = pkgs.jovianPackages.inputplumber;
};
```
`steamos-manager` is ordered `after = [ "inputplumber.service" ]`. — [Jovian steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- nixpkgs InputPlumber module is a simple `services.inputplumber.enable` systemd service. — [nixpkgs inputplumber.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/inputplumber.nix)
- Jovian overlay provides `jovianPackages.inputplumber`; docs listed version 0.78.0. — [Jovian overlay.nix](https://github.com/Jovian-Experiments/Jovian-NixOS/blob/development/overlay.nix); [Jovian packages](https://jovian-experiments.github.io/Jovian-NixOS/packages.html)
- bayazidbh, 2025-12-18: "It was a conflict with jovian's steam.nix enabling inputplumber." Mouse emulation failed in Game Mode and Desktop Mode while InputPlumber was active. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- Current bayazidbh config:
```nix
# Disable InputPlumber ROG Ally input support to avoid HHD conflict
services.inputplumber.enable = lib.mkForce false; # use 'lib.mkForce false;' in case of Jovian
# Disable PowerStation TDP control support to avoid HHD conflict
services.powerstation.enable = false;
```
— [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)
- unlsycn:
```nix
# does not work with inputplumber
services.inputplumber.enable = mkForce false;
services.powerstation.enable = mkForce false;
services.tuned.enable = mkForce false;
```
— [unlsycn handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix)
- unlsycn Jovian fork still contains InputPlumber resume workarounds for Ally when InputPlumber is enabled, citing InputPlumber issue 241. — [unlsycn ally-z1e workarounds.nix](https://raw.githubusercontent.com/unlsycn/Jovian-NixOS/development/modules/devices/rog-ally-z1e/workarounds.nix)
- CachyOS Ally report, 2026-06-18: InputPlumber fights HHD; disable is not enough because it is D-Bus activated; mask or remove it. That report is CachyOS, not NixOS. — [r/LinuxOnAlly HHD Ally](https://www.reddit.com/r/LinuxOnAlly/comments/1u8rz31/getting_handheld_daemonhhd_tdp_fan_rgb_buttons/)

### Inferences
- On NixOS, `services.inputplumber.enable = false` is insufficient if Jovian sets it true; `lib.mkForce false` is the pattern used by both working configs.
- Disabling InputPlumber may leave `steamos-manager` without its declared input dependency. HHD is then the controller stack; SteamOS Manager TDP/input features may degrade.
- InputPlumber-only Ally setups are a different stack from HHD. Mixing them is the failure mode reported in Dec 2025.

### Gaps
- No Jovian option such as `jovian.steam.inputplumber.enable` was found.
- No current Jovian source comment was found documenting HHD coexistence.
- Effect of disabling InputPlumber on Jovian desktop-mode switching, QAM, and SteamOS Manager on Plasma was not retested in 2026–2027.

## ROG Ally specific quirks: mouse mode, Steam Input crashes in Plasma, touch in desktop mode

### Takeaway
HHD mouse mode is hold Armoury Crate / ROG button so the right stick becomes a mouse. On NixOS Ally + Plasma, Steam Input and gamepad buttons crashed Steam in Desktop Mode; Game Mode was reported working after InputPlumber was disabled. Touch reached games launched outside Steam, and Game Mode, but not Steam games in Plasma. The last first-hand NixOS report (2026-02-07) still treated Desktop Mode Steam input as broken.

### Cited Findings
- HHD Ally extra step: "You can hold the ROG Crate button to switch to the ROG Ally's Mouse mode to turn the right stick into a mouse." ROG/Armoury combos are unsupported; use ROG swap. — [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md)
- HHD Ally controller plugin matches DMI containing `ROG Ally RC71L`. Settings include controller emulation, swap Xbox/Armoury, swap ROG and Menu/View, IMU, and limits. — [hhd v4.1.12 rog_ally/__init__.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/hhd/device/rog_ally/__init__.py); [controllers.yml](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/hhd/device/rog_ally/controllers.yml)
- 2025-12-06 issues on Ally + Plasma: right-stick mouse movement failed in Game Mode and Desktop Mode; Steam/Home/View crashed Steam in Desktop Mode only; Controller Test / Edit Desktop Layout crashed Steam in Desktop Mode for both K&M and DualSense/Xbox emulation. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- Same reporter: Game Mode / gamescope-session input otherwise worked; Plasma X11 had the same Desktop Mode issues as Wayland. They suspected libextest (`wrong ELF class: ELFCLASS32`). — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- 2025-12-18: after disabling InputPlumber, remaining problems were "extest, SteamInput, and Steam on NixOS"; Game Mode worked. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- 2025-12-18 touch notes:
  1. Games from faugus-launcher accepted touch.
  2. Games from Steam on Plasma Wayland did not accept touch, but did accept mouse/keyboard including HHD K&M.
  3. Steam Game Mode touch and controller worked.
  — [Jovian discussion 530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)
- Current bayazidbh Steam config sets `programs.steam.extest.enable = false`. The Dec 2025 snapshot had `extest.enable = true`. — [bayazidbh configuration.nix main](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); [configuration.nix 6b9e5a9](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/6b9e5a9160152b54a6c68037f86925e71e609b3d/bbh-ally-nixos/configuration.nix)
- 2026-02-07 README known issues: "Steam on Desktop Mode cannot handle the ROG Ally input device. It will crash as soon as you press any buttons that isn't the standard keyboard and mouse input from the HHD Keyboard & Mouse mode (press and hold ROG button)." HHD K&M is described as the only Desktop Mode input without a physical keyboard/mouse. — [bayazidbh README](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)
- Same README: Game Mode may show a blank screen after intro animation, correlated with USB dock/hub/peripherals and display device ID. Setup is described as living in Game Mode. — [bayazidbh README](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/README.md)
- unlsycn, 2025-12-13: their kernel/fork did not enable gamepad input in Desktop Mode; only touch worked. Their handheld module uses GNOME, not Plasma. — [Jovian discussion 530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530); [unlsycn handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix)
- HHD udev hides Ally HID devices from SDL/Proton:
```
SUBSYSTEMS=="usb|hidraw", ATTRS{idVendor}=="0b05", ATTRS{idProduct}=="1b4c", MODE="000", GROUP="root", TAG-="uaccess", RUN+="/bin/chmod 000 /dev/%k"
SUBSYSTEMS=="usb|hidraw", ATTRS{idVendor}=="0b05", ATTRS{idProduct}=="1abe", MODE="000", GROUP="root", TAG-="uaccess", RUN+="/bin/chmod 000 /dev/%k"
```
Comment: "Banish Ally HID devices to oblivion since they crash SDL/Proton controller handlers". — [hhd 83-hhd.rules](https://raw.githubusercontent.com/hhd-dev/hhd/master/usr/lib/udev/rules.d/83-hhd.rules)
- Jovian Steam docs: Plasma desktop switching uses `jovian.steam.desktopSession = "plasma"`. Traditional display managers cannot be combined with `jovian.steam.autoStart`. — [Jovian Steam docs](https://jovian-experiments.github.io/Jovian-NixOS/steam.html)
- Current bayazidbh Jovian config: `jovian.steam.desktopSession = "plasma"`, SDDM disabled because it cannot be used with Jovian gamescope session, `defaultSession = "gamescope-wayland"`. — [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix)

### Inferences
- For Plasma Desktop Mode on this stack, plan on HHD keyboard/mouse mode (hold ROG/Armoury) rather than Steam Input gamepad mode.
- Steam Input crashes appear specific to Steam in Desktop Mode on NixOS, not to gamescope Game Mode.
- Touch failure in Steam Desktop Mode looks like a Steam/NixOS session issue, because non-Steam launchers and Game Mode received touch.
- Disabling extest is the later community workaround; it was not proven to restore Steam gamepad mode in Plasma.

### Gaps
- No 2026 H2 / 2027 report was found retesting Steam Input on Plasma with HHD 4.1.12, current Jovian, and current kernels.
- Root cause of Steam Desktop Mode crashes (extest vs Steam Input vs hidden Ally hidraw vs NixOS Steam wrapper) was not confirmed by HHD maintainers in issue 267.
- Mouse-mode right-stick behavior after InputPlumber disable was implied fixed in Dec 2025, but the Feb 2026 README still emphasizes K&M as the Desktop Mode path without a fresh mouse-mode confirmation.

## Does HHD overlay work inside gamescope/Jovian?

### Takeaway
HHD overlay is a gamescope overlay opened by double-tapping the side menu button, with `hhd-ui` as the desktop app. NixOS puts `hhd-ui` and `lsof` on the HHD service PATH for that. Game Mode input was reported working on Jovian Ally configs, but no primary source explicitly confirmed the HHD overlay UI itself rendering inside Jovian gamescope.

### Cited Findings
- HHD README: features are available "through a gamescope overlay, accessible through double tapping the side menu button of the device, and a desktop app." — [hhd master readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/master/readme.md)
- Overlay plugin looks up `hhd-ui.AppImage`, `hhd-ui-dbg`, or `hhd-ui`, injects into gamescope with `DISPLAY` and `STEAM_OVERLAY=1`, and uses desktop launch with `HHD_MANAGED=1`. — [hhd v4.1.12 overlay.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/hhd/plugins/overlay/overlay.py)
- Gamescope detection uses `lsof -c gamescope-wl` and X11 sockets under `/tmp/.X11-unix/`. Overlay window class is `dev.hhd.hhd-ui`. — [hhd v4.1.12 overlay/x11.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/hhd/plugins/overlay/x11.py)
- Keyboard shortcuts that open overlays are gated on `is_gamescope_running()`. QAM can be sent as Ctrl+1/Ctrl+2. — [hhd v4.1.12 overlay/__init__.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/hhd/plugins/overlay/__init__.py)
- nixpkgs HHD service adds `cfg.ui.package` and `pkgs.lsof` to PATH when UI is enabled, matching overlay lookup needs. — [nixpkgs handheld-daemon.nix master](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/services/hardware/handheld-daemon.nix)
- CachyOS HHD notes (not NixOS): overlay is Game Mode only; desktop uses the Handheld Daemon app; desktop journal `Overlay thread died` is expected outside gamescope. — [HHD-on-CachyOS README](https://github.com/rgvxsthi/HHD-on-CachyOS/blob/main/README.md)
- bayazidbh, 2025-12-18: "everything otherwise works perfectly when under Gamescope Session" after InputPlumber was disabled. That comment is about input, not an explicit overlay screenshot/log. — [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- Jovian uses its own gamescope and gamescope-session packages, not necessarily nixpkgs gamescope. — [Jovian steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- Decky on Jovian needed CEF remote debugging. unlsycn writes `~/.local/share/Steam/.cef-enable-remote-debugging`; bayazidbh writes `~/.steam/steam/.cef-enable-remote-debugging`. — [unlsycn handheld/default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/modules/handheld/default.nix); [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); [Jovian discussion 530](https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/530)

### Inferences
- If Jovian gamescope still exposes X11 sockets named like `gamescope-wl`, HHD overlay attach logic can work. That was not verified against current Jovian gamescope process names.
- Overlay success on Bazzite/CachyOS does not prove Jovian NixOS overlay success, especially given upstream's Nix warning.
- Desktop Plasma should use `hhd-ui`, not the gamescope overlay.

### Gaps
- No Jovian discussion, HHD issue, or config README explicitly states "HHD overlay opens in Jovian Game Mode on Ally."
- No confirmation that Jovian gamescope process name still matches `gamescope-wl` used by HHD `lsof`.
- No confirmation that nixpkgs `handheld-daemon-ui` 3.4.2 matches HHD 4.1.12 overlay protocol.

## Any extra udev, hid-asus, asus-wmi, or firmware needs

### Takeaway
HHD ships Ally-specific udev rules that hide ASUS HID nodes `0b05:1b4c` and `0b05:1abe`, plus emulated controller VID `5335`. Ally TDP/fans need `asus-wmi` sysfs. MCU firmware minimum cited in kernel discussions is 319 for original Ally. nixos-hardware Ally module does not add these handheld bits. Community configs also add Steam GPU-clock udev rules and an Ally fingerprint USB power rule.

### Cited Findings
- nixpkgs HHD installs upstream `83-hhd.rules` and `83-hhd.hwdb` via udev packages. — [nixpkgs hhd package.nix](https://raw.githubusercontent.com/NixOS/nixpkgs/master/pkgs/by-name/hh/hhd/package.nix)
- HHD udev rules grant uaccess to emulated controllers VID `5335`, DualSense hidraw, and motion sensors; they hide Ally HID `1b4c` and `1abe`. — [hhd 83-hhd.rules](https://raw.githubusercontent.com/hhd-dev/hhd/master/usr/lib/udev/rules.d/83-hhd.rules)
- Userspace HHD docs load `uhid` to avoid rw errors. — [hhd v4.1.12 hhd-user.conf](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/usr/lib/modules-load.d/hhd-user.conf); [hhd v4.1.12 readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/readme.md)
- HHD credits kernel drivers including `asus-wmi`. — [hhd master readme.md](https://raw.githubusercontent.com/hhd-dev/hhd/master/readme.md)
- Adjustor Ally TDP/fan paths require `asus-nb-wmi` PPT and thermal-policy nodes plus `asus_custom_fan_curve` hwmon. Extreme standby uses `/sys/devices/platform/asus-nb-wmi/mcu_powersave` and is off unless `HHD_ALLY_POWERSAVE` is set; comment says this setting can mess up the controller. — [hhd v4.1.12 adjustor/drivers/asus/__init__.py](https://raw.githubusercontent.com/hhd-dev/hhd/v4.1.12/src/adjustor/drivers/asus/__init__.py)
- Kernel hid-asus discussions: original Ally MCU firmware minimum 319; Ally X 313. Below that, suspend/resume hacks were used. — [Ally suspend/resume patch discussion](https://patchew.org/linux/20250225081744.92841-1-luke@ljones.dev/20250225081744.92841-3-luke@ljones.dev/)
- Mainline `hid-asus.c` fetched 2027-01-01 already contains Ally MCU version checks (`ROG_ALLY_MIN_MCU 319`) and Ally report size constants. Full gamepad configuration series v20 was still under review on 2026-12-18. — [torvalds hid-asus.c](https://github.com/torvalds/linux/blob/master/drivers/hid/hid-asus.c); [PATCH v20](https://lore-kernel.gnuweeb.org/linux-input/20261218141159.123734-1-denis.benato@linux.dev/)
- nixos-hardware Ally RC71L: kernel >= 6.5 for performance/audio/bluetooth; no hid-asus or HHD settings. — [nixos-hardware rc71l](https://raw.githubusercontent.com/NixOS/nixos-hardware/master/asus/ally/rc71l/default.nix)
- bayazidbh imports `nixos-hardware.nixosModules.asus-ally-rc71l` and adds udev rules for amdgpu `power_dpm_force_performance_level` / `pp_od_clk_voltage`, plus Ally fingerprint USB `1c7a:0588` power/control auto. Same GPU udev rules exist in the unlsycn Ally Jovian fork. — [bayazidbh flake.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/flake.nix); [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); [unlsycn perf-control.nix](https://raw.githubusercontent.com/unlsycn/Jovian-NixOS/development/modules/devices/rog-ally-z1e/perf-control.nix)
- bayazidbh also enables `hardware.uinput.enable`, `hardware.steam-hardware.enable`, and later `hardware.xone.enable` (xone previously failed to build on CachyOS 6.18). — [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); [hhd issue 267](https://github.com/hhd-dev/hhd/issues/267)
- Jovian steam module preloads `ntsync`, `hid_nintendo`, `hid_playstation`. — [Jovian steam.nix](https://raw.githubusercontent.com/Jovian-Experiments/Jovian-NixOS/development/modules/steam/steam.nix)
- `services.asusd` is enabled in both bayazidbh and unlsycn Ally configs, despite the 2024 asusd/HHD TDP interference report. — [bayazidbh configuration.nix](https://raw.githubusercontent.com/bayazidbh/nixos-configuration/main/bbh-ally-nixos/configuration.nix); [unlsycn rogue default.nix](https://raw.githubusercontent.com/unlsycn/flakes/main/system/hosts/x86_64-linux/rogue/default.nix); [hhd issue 75](https://github.com/hhd-dev/hhd/issues/75)

### Inferences
- Extra udev beyond the HHD package is not strictly required for HHD itself, but Steam GPU controls and the Ally fingerprint reader used community extra rules.
- `asus-wmi` / `asus-nb-wmi` must be present for HHD Ally TDP. `acpi_call` is not the Ally TDP backend.
- Firmware: keep Ally MCU at >= 319 if following kernel suspend guidance. BIOS version on the Dec 2025 Ally report was RC71L.341 (2024-09-02); that is historical, not a current requirement.
- Enabling `asusd` alongside HHD TDP is a known interference risk even though current community configs still do it.

### Gaps
- Current `rogbee` MCU/BIOS versions were not inspected.
- Whether nixpkgs HHD udev rules are sufficient on current kernels without handheld hid-asus patches was not retested.
- `83-hhd.hwdb` contents were not fetched.
- No NixOS module was found that installs Bazzite Ally firmware quirks.

## Kernel recommendation and open risks for rogbee

### Kernel recommendation
Use CachyOS `linux-cachyos-deckify` via `github:xddxdd/nix-cachyos-kernel/release`, pinned overlay, and attic cache `https://attic.xuyh0120.win/lantian`. That is the handheld kernel CachyOS documents, the kernel bayazidbh used when HHD buttons started working in Dec 2025, and the available Nix packaging with a binary cache. Do not rely on stock NixOS or Jovian Valve kernels for Ally HHD buttons without a fresh test. Treat `latest-zen4` as a later performance fallback used by one config, not as the handheld-specific choice.

### Open risks
- Upstream HHD currently advises against Nix; claims ~20% of functionality silently breaks.
- Desktop Mode Steam Input / touch on Plasma remained broken in the last detailed NixOS Ally report (2026-02-07).
- Jovian enables InputPlumber for steamos-manager; HHD requires forcing it off.
- TDP on nixpkgs is now packaged, but Ally TDP on NixOS is not confirmed by a 2026–2027 primary success report. asusd/PowerStation/TuneD/SteamOS Manager can fight it.
- HHD overlay in Jovian gamescope is designed to work but not explicitly confirmed.
- Full Ally hid-asus gamepad support was still unmerged as of 2026-12-18.
- Chaotic-Nyx died in Dec 2025 and later returned; deckify on Nix is currently documented on nix-cachyos-kernel, not on the fetched Nyx package list.
- nixpkgs HHD package rename landed on master 2027-01-01; unstable channel lag is possible.
- bayazidbh later reported Game Mode blank screens tied to USB docks and advised living in Game Mode.
