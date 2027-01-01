# Notes for the next agent

Check this file before changing `rogbee` or bumping nixpkgs.

## Binary caches

`flake.nix` `nixConfig` lists the caches this repo needs, besides `cache.nixos.org`:

- `https://nix-community.cachix.org`
- `https://cache.manic.systems` for `ncro`
- `https://symbolics.cachix.org` for Autolith
- `https://cache.lantian.pub/lantian` for `linux-cachyos-deckify`
- `https://nyx-cache.chaotic.cx` for Jovian packages such as `scx-scheds`

`nix build` of this flake should use those caches after the flake config is accepted. Do not pass `--option substituters "https://cache.nixos.org"` alone: that replaces the cache list and forces local builds of the CachyOS kernel and `ncro`.

On an installed NixOS host, `ncro` is the only substituter and those caches are its upstreams. `hydra.lab004.dev` is a PureDarwin cache and is not part of this flake.

On Fedora Home Manager, the `ncro` user service must store its route database under `~/.local/state/ncro`. The default `/var/lib/ncro` is not writable by the user service. On Orion, `127.0.0.1:8080` is Melissa's UI, so the Home Manager service listens on `127.0.0.1:8180` and Nix substituters point there. NixOS hosts keep ncro on `8080`.

## Installed rogbee flake

The Ally keeps only `/etc/nixos/flake.nix`, `/etc/nixos/flake.lock`, and `/etc/nixos/hardware-configuration.nix`. The flake input is `github:svin24/nix`, and the system is `nixosModules.rogbee` plus that hardware file.

`rogbee-install` on the installer ISO writes those files. Do not use Calamares for this install: it writes a stock `configuration.nix`.

The 3-day update runs `nix flake update nix-config --flake /etc/nixos`, then `nixos-upgrade`. Pushing `master` is enough to change the installed system. Do not edit files on the Ally for ordinary updates.

Push this layout before building the installer ISO. The public `master` must already export `nixosModules.rogbee`, or `rogbee-install` will lock a revision that cannot build the handheld.

## Handheld Daemon package name

`rogbee` enables `services.handheld-daemon`. On the current nixpkgs pin, that package does not build.

- Locked nixpkgs: `0a961f2ba865a8881a7689536f72d7a37a9b0c9b` (`nixos-unstable`, 2026-12-29).
- The derivation is still named `handheld-daemon`.
- The installed wheel metadata name is `hhd` (`hhd-4.1.12.dist-info`).
- `pythonMetadataCheckPhase` looks up the derivation `pname`, finds no metadata for `handheld-daemon`, and exits 1.
- Upstream fix: [NixOS/nixpkgs#607314](https://github.com/NixOS/nixpkgs/pull/607314), merged 2027-01-01 as `d221abf9e9b765b591e8d6bb98696e7dca5d10c5`. It renames the package to `hhd`.
- As of 2027-01-01 10:54 EEST, current `nixos-unstable` was still `0a961f2` and still exposed `handheld-daemon`, not `hhd`.

Local workaround, in `modules/handheld/default.nix`:

```nix
handheld-daemon = prev.handheld-daemon.overrideAttrs {
  pname = "hhd";
};
```

### Check whether the official cache has the fixed package

Do this before dropping the overlay. Do not run a full system build just to check.

```bash
# 1. Has nixos-unstable picked up the rename?
nix eval --raw github:NixOS/nixpkgs/nixos-unstable#hhd.pname
nix flake metadata github:NixOS/nixpkgs/nixos-unstable

# 2. After the flake pin includes that revision, is the official cache serving it?
nix eval --raw .#nixosConfigurations.rogbee.pkgs.hhd.outPath
nix path-info --store https://cache.nixos.org "$(nix eval --raw .#nixosConfigurations.rogbee.pkgs.hhd.outPath)"
```

Drop the overlay only when all of these are true:

- The flake's nixpkgs pin evaluates `pkgs.hhd`.
- `services.handheld-daemon.package` resolves to that `hhd` package, either directly or through the `handheld-daemon` alias.
- `cache.nixos.org` has the `hhd` output, or a local build of `pkgs.hhd` succeeds without the overlay.

Until then, keep the overlay. A `nix build` of `rogbee-vm` still needs the `pname = "hhd"` override on the current pin.
