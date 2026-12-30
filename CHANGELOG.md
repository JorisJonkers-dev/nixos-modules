# Changelog

## [0.5.3](https://github.com/JorisJonkers-dev/nixos-modules/compare/v0.5.2...v0.5.3) (2026-12-30)


### Bug Fixes

* **ci:** cancel superseded runs and skip label events ([#36](https://github.com/JorisJonkers-dev/nixos-modules/issues/36)) ([73097cf](https://github.com/JorisJonkers-dev/nixos-modules/commit/73097cfcb4b84ab7e1384fdb80f51fcce7ec52b1))

## [0.5.2](https://github.com/JorisJonkers-dev/nixos-modules/compare/v0.5.1...v0.5.2) (2026-12-11)


### Bug Fixes

* **k3s:** pass an agent's join token as services.k3s.tokenFile ([#39](https://github.com/JorisJonkers-dev/nixos-modules/issues/39)) ([fe8fa82](https://github.com/JorisJonkers-dev/nixos-modules/commit/fe8fa82694f316b4f0565195527a6395c0d3e479))

## [0.5.1](https://github.com/JorisJonkers-dev/nixos-modules/compare/v0.5.0...v0.5.1) (2026-11-12)


### Bug Fixes

* **hygiene:** never cancel a run of the required hygiene checks ([#34](https://github.com/JorisJonkers-dev/nixos-modules/issues/34)) ([f3af422](https://github.com/JorisJonkers-dev/nixos-modules/commit/f3af422f23e6479748412a8bb1c22577ac936410))

## [0.5.0](https://github.com/JorisJonkers-dev/nixos-modules/compare/v0.4.1...v0.5.0) (2026-11-10)


### Features

* **desktop:** GNOME desktop and desktop/laptop tuning modules ([#31](https://github.com/JorisJonkers-dev/nixos-modules/issues/31)) ([d0061fe](https://github.com/JorisJonkers-dev/nixos-modules/commit/d0061fe54ee0750bb908c84b7eb56d9d90f1a51e))
* devWorkstation role tracer, kotlin-lsp package and a built example workstation ([#26](https://github.com/JorisJonkers-dev/nixos-modules/issues/26)) ([4148ecd](https://github.com/JorisJonkers-dev/nixos-modules/commit/4148ecd9a3a0b581974867f40c58de176d62e763))
* **hardware:** AMD CPU and laptop modules ([#29](https://github.com/JorisJonkers-dev/nixos-modules/issues/29)) ([431f2dc](https://github.com/JorisJonkers-dev/nixos-modules/commit/431f2dce00b3179316d7c779033e8450b4b1bfc8))
* **roles:** complete devWorkstation: groups, runtimes, Docker and setup wrapper ([#30](https://github.com/JorisJonkers-dev/nixos-modules/issues/30)) ([5e5748d](https://github.com/JorisJonkers-dev/nixos-modules/commit/5e5748d60862e052a12631915441ae3d753ede6d))
* **roles:** unfree allow-list and APU/discrete modes for the AMD GPU role ([#28](https://github.com/JorisJonkers-dev/nixos-modules/issues/28)) ([cbaffd6](https://github.com/JorisJonkers-dev/nixos-modules/commit/cbaffd6163391fe9f40040373c168c6ea42ddbda))

## [0.4.1](https://github.com/JorisJonkers-dev/nixos-modules/compare/v0.4.0...v0.4.1) (2026-10-19)


### Bug Fixes

* **k3s:** want requiredServices instead of requiring them, so restarting one never stops k3s ([#14](https://github.com/JorisJonkers-dev/nixos-modules/issues/14)) ([e5dac3d](https://github.com/JorisJonkers-dev/nixos-modules/commit/e5dac3d32a216b2cc4ae9632444f6bb945b8f8e4))

## [0.4.0](https://github.com/JorisJonkers-dev/nix-platform/compare/v0.3.0...v0.4.0) (2026-06-29)


### Features

* extract reusable nix platform modules ([#6](https://github.com/JorisJonkers-dev/nix-platform/issues/6)) ([12a5dfc](https://github.com/JorisJonkers-dev/nix-platform/commit/12a5dfcc7a671a610d4c782a101e8da88852a7a2))

## [0.3.0](https://github.com/JorisJonkers-dev/nix-platform/compare/v0.2.0...v0.3.0) (2026-06-29)


### Features

* add deploy-v2 nix platform roles ([#3](https://github.com/JorisJonkers-dev/nix-platform/issues/3)) ([767f1a4](https://github.com/JorisJonkers-dev/nix-platform/commit/767f1a4780061521d18e5e5de9339130a549aa43))

## [0.2.0](https://github.com/JorisJonkers-dev/nix-platform/compare/v0.1.0...v0.2.0) (2026-06-28)


### Features

* assemble reusable nix platform flake ([#1](https://github.com/JorisJonkers-dev/nix-platform/issues/1)) ([9bf9705](https://github.com/JorisJonkers-dev/nix-platform/commit/9bf97054ad3c39e344ee366e372a42501a9a12ff))
* **t1000:** add ntfs3g userspace tools to system PATH ([#198](https://github.com/JorisJonkers-dev/nix-platform/issues/198)) ([cd3b163](https://github.com/JorisJonkers-dev/nix-platform/commit/cd3b16379f7ed24fc53a8891a4184471368a5e9b))
* **t1000:** declare second M.2 as btrfs /srv/backup in disko ([#196](https://github.com/JorisJonkers-dev/nix-platform/issues/196)) ([2ee2569](https://github.com/JorisJonkers-dev/nix-platform/commit/2ee2569f5d1448eb09ddde34473548c7c496e7a6))


### Bug Fixes

* **dns:** cap nameservers at 3 to stay under glibc MAXNS ([#184](https://github.com/JorisJonkers-dev/nix-platform/issues/184)) ([4aa5d61](https://github.com/JorisJonkers-dev/nix-platform/commit/4aa5d61aded854242e8f467b647672da761f9faf))
* **dns:** Cloudflare upstream fleet-wide + ndots:2 on Jellyfin ([#178](https://github.com/JorisJonkers-dev/nix-platform/issues/178)) ([600c282](https://github.com/JorisJonkers-dev/nix-platform/commit/600c282c306b71e864d92576c02f35089e0be39e))
* **dns:** write /etc/resolv.conf statically, disable openresolv merge ([#188](https://github.com/JorisJonkers-dev/nix-platform/issues/188)) ([133e3dd](https://github.com/JorisJonkers-dev/nix-platform/commit/133e3dd20ec6333736d386f16463a4be6e2a6148))
* **downloads:** make /srv/media-incomplete writable by qBittorrent ([#681](https://github.com/JorisJonkers-dev/nix-platform/issues/681)) ([c680bd8](https://github.com/JorisJonkers-dev/nix-platform/commit/c680bd82cfee4f600b8bfa680f76f03557290b25))
* **t1000:** nofail + device-timeout on /srv/backup mounts ([#197](https://github.com/JorisJonkers-dev/nix-platform/issues/197)) ([e9623cf](https://github.com/JorisJonkers-dev/nix-platform/commit/e9623cf33038a87636d12ef6738af8a689fcee1f))
* **t1000:** pin disko disk.main to by-id path ([#199](https://github.com/JorisJonkers-dev/nix-platform/issues/199)) ([eb801e1](https://github.com/JorisJonkers-dev/nix-platform/commit/eb801e13fe4c351aae9f53a3482c58ba1850df0c))


### Reverts

* t1000 /srv/media — drop redundant device= mount options ([#233](https://github.com/JorisJonkers-dev/nix-platform/issues/233)) ([aeb59dc](https://github.com/JorisJonkers-dev/nix-platform/commit/aeb59dcb56363be4690d3ee9e6910e8e808c486d))

## 0.1.0

- Initial reusable NixOS module flake for JorisJonkers-dev platform hosts.
