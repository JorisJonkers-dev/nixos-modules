{
  description = "Reusable NixOS modules and helpers for JorisJonkers-dev platform hosts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-kit.url = "github:JorisJonkers-dev/agent-kit";
    agent-kit.flake = false;
  };

  outputs = {
    self,
    nixpkgs,
    agent-kit,
  }: let
    lib = nixpkgs.lib;
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    forAllSystems = lib.genAttrs systems;
    mkPkgs = system: import nixpkgs {inherit system;};
    moduleFixture = system:
      import ./tests/module-fixture.nix {
        inherit self nixpkgs system;
      };
    agentKitPackages = import "${agent-kit}/registry/generated/nixos/packages.nix";
    devWorkstationRole = import ./modules/nixos/roles/dev-workstation.nix {
      inherit self agentKitPackages;
    };
  in {
    nixosModules = rec {
      base = ./modules/nixos/base.nix;
      k3s = ./modules/nixos/k3s.nix;
      unfree = ./modules/nixos/unfree.nix;

      roleK3sBootstrap = ./modules/nixos/roles/k3s-bootstrap.nix;
      roleK3sServer = ./modules/nixos/roles/k3s-server.nix;
      roleK3sAgent = ./modules/nixos/roles/k3s-agent.nix;
      roleTailscaleSubnetRouter = ./modules/nixos/roles/tailscale-subnet-router.nix;
      roleLonghornNode = ./modules/nixos/roles/longhorn-node.nix;
      roleGpuUtility = ./modules/nixos/roles/gpu-utility.nix;
      roleGpuAmd = ./modules/nixos/roles/gpu-amd.nix;
      roleGpuNvidia = ./modules/nixos/roles/gpu-nvidia.nix;
      roleNodeLabelApplier = ./modules/nixos/roles/node-label-applier.nix;
      roleDevWorkstation = devWorkstationRole;

      serviceTailscale = ./modules/nixos/services/tailscale.nix;
      serviceMediaStorage = ./modules/nixos/services/media-storage.nix;
      serviceSamba = ./modules/nixos/services/samba.nix;
      serviceOllamaRocm = ./modules/nixos/services/ollama-rocm.nix;
      serviceBtrfsBackupSnapshots = ./modules/nixos/services/btrfs-backup-snapshots.nix;

      roleControlPlane = roleK3sServer;
      roleWorker = roleK3sAgent;
      roleNetworkTailscale = roleTailscaleSubnetRouter;
      roleStorageLonghorn = roleLonghornNode;
      roleAcceleratorGpu = roleGpuUtility;
      roleGpuAMD = roleGpuAmd;
      roleGpuNVIDIA = roleGpuNvidia;

      hardwareAmdCpu = ./modules/nixos/hardware/amd-cpu.nix;
      hardwareLaptop = ./modules/nixos/hardware/laptop.nix;
      hardwareRaspberryPiAarch64 = ./modules/nixos/hardware/raspberry-pi-aarch64.nix;
      imageRaspberryPiSdImage = ./modules/nixos/image/raspberry-pi-sd-image.nix;

      desktopGnome = ./modules/nixos/desktop/gnome.nix;
      desktopTuning = ./modules/nixos/desktop/tuning.nix;

      roles = {
        k3sBootstrap = roleK3sBootstrap;
        k3sServer = roleK3sServer;
        k3sAgent = roleK3sAgent;
        tailscaleSubnetRouter = roleTailscaleSubnetRouter;
        longhornNode = roleLonghornNode;
        gpuUtility = roleGpuUtility;
        gpuAmd = roleGpuAmd;
        gpuNvidia = roleGpuNvidia;
        nodeLabelApplier = roleNodeLabelApplier;
        devWorkstation = devWorkstationRole;
        controlPlane = roleControlPlane;
        worker = roleWorker;
        networkTailscale = roleNetworkTailscale;
        storageLonghorn = roleStorageLonghorn;
        acceleratorGpu = roleAcceleratorGpu;
      };

      services = {
        tailscale = serviceTailscale;
        mediaStorage = serviceMediaStorage;
        samba = serviceSamba;
        ollamaRocm = serviceOllamaRocm;
        btrfsBackupSnapshots = serviceBtrfsBackupSnapshots;
      };

      desktop = {
        gnome = desktopGnome;
        tuning = desktopTuning;
      };

      platform = {
        unfree = unfree;
      };

      default = {
        imports = [
          base
          k3s
        ];
      };
    };

    lib = {
      nodeContractLabels = import ./lib/nixos/node-contract-labels.nix {
        inherit lib;
      };
    };

    overlays.default = final: _prev: {
      kotlin-lsp = final.callPackage ./pkgs/kotlin-lsp/package.nix {};
    };

    # The upstream binary distribution is x86_64-linux only.
    # Both upstream binary distributions are x86_64-linux only.
    packages.x86_64-linux = let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfreePredicate = pkg: lib.getName pkg == "kotlin-lsp";
      };
    in {
      kotlin-lsp = pkgs.callPackage ./pkgs/kotlin-lsp/package.nix {};
      opencode = pkgs.callPackage ./pkgs/opencode/package.nix {};
    };

    checks = forAllSystems (
      system: let
        pkgs = mkPkgs system;
        fixture = moduleFixture system;
        fixtureDrvPath = builtins.unsafeDiscardStringContext fixture.config.system.build.toplevel.drvPath;
      in
        (lib.optionalAttrs (system == "x86_64-linux") {
          workstation-example = let
            workstation = import ./tests/workstation-example.nix {
              inherit self nixpkgs;
              system = "x86_64-linux";
            };
            cfg = workstation.config;
            rolePackages = cfg.platformBlueprints.roles.devWorkstation.packages;
            installedOutPaths = map (pkg: pkg.outPath) cfg.environment.systemPackages;
            installedNames = map lib.getName cfg.environment.systemPackages;
            # The groups the example leaves at their defaults: android is off.
            expectedEntries = agentKitPackages.core ++ agentKitPackages.kubernetes ++ agentKitPackages.latex ++ agentKitPackages.polyglot;
            entryPackages = lib.zipListsWith (entry: pkg: {inherit entry pkg;}) expectedEntries rolePackages;
            missing = lib.findFirst ({pkg, ...}: !builtins.elem pkg.outPath installedOutPaths) null entryPackages;
            androidNames = map (entry: lib.last (lib.splitString "." entry.attr)) agentKitPackages.android;
          in
            # x86_64 provides every entry, so the lists line up one to one; a
            # shorter list would make zipListsWith skip entries silently.
            assert lib.assertMsg (builtins.length rolePackages == builtins.length expectedEntries) "devWorkstation resolved ${toString (builtins.length rolePackages)} of ${toString (builtins.length expectedEntries)} packages of its default groups";
            assert lib.assertMsg (missing == null) "workstation-example must install agent-kit package ${missing.entry.attr}";
            assert lib.assertMsg (!(lib.any (name: builtins.elem name installedNames) androidNames)) "the android group is off by default";
            assert lib.assertMsg cfg.virtualisation.docker.rootless.enable "rootless Docker is the default container engine";
            assert lib.assertMsg cfg.virtualisation.docker.rootless.setSocketVariable "rootless Docker must point DOCKER_HOST at the user socket";
            assert lib.assertMsg (!cfg.virtualisation.docker.enable) "the rootful daemon stays off by default";
            assert lib.assertMsg cfg.programs.nix-ld.enable "nix-ld runs the prebuilt binaries agent-kit downloads";
            assert lib.assertMsg (builtins.elem "agent-kit-setup" installedNames) "agent-kit-setup is installed";
            assert lib.assertMsg (builtins.elem "vault" cfg.platformBlueprints.unfree.packages) "vault is allowed while the kubernetes group is on";
            # References the built toplevel, unlike module-fixture's drvPath,
            # so `nix flake check` builds the whole example workstation.
              pkgs.runCommand "nixos-modules-workstation-example" {} ''
                ln -s ${workstation.config.system.build.toplevel} "$out"
              '';

          gpu-amd-modes = let
            apu = import ./tests/workstation-example.nix {
              inherit self nixpkgs;
              system = "x86_64-linux";
            };
            discrete = lib.nixosSystem {
              system = "x86_64-linux";
              modules = [
                self.nixosModules.roleGpuAmd
                (
                  {...}: {
                    boot.loader.grub.enable = false;
                    fileSystems."/".device = "gpu-amd-discrete-root";
                    fileSystems."/".fsType = "ext4";
                    system.stateVersion = "25.05";

                    platformBlueprints.roles.gpuAmd = {
                      enable = true;
                      mode = "discrete";
                    };
                  }
                )
              ];
            };
            apuUnfree = apu.config.platformBlueprints.unfree.packages;
            discreteUnfree = discrete.config.platformBlueprints.unfree.packages;
            isRocmName = name: lib.hasPrefix "rocm" name || lib.hasPrefix "hip" name;
          in
            # An APU has no compute queue, so ROCm, overdrive and LACT must stay
            # off and must not pull unfree compute packages into the predicate.
            assert lib.assertMsg (!apu.config.hardware.amdgpu.overdrive.enable) "gpu-amd-modes: an APU must not enable amdgpu overdrive";
            assert lib.assertMsg (!apu.config.services.lact.enable) "gpu-amd-modes: an APU must not enable LACT";
            assert lib.assertMsg (builtins.filter isRocmName apuUnfree == []) "gpu-amd-modes: an APU must not allow unfree ROCm packages";
            assert lib.assertMsg discrete.config.hardware.amdgpu.overdrive.enable "gpu-amd-modes: a discrete card must enable amdgpu overdrive";
            assert lib.assertMsg discrete.config.services.lact.enable "gpu-amd-modes: a discrete card must enable LACT";
            assert lib.assertMsg (builtins.any (name: lib.hasPrefix "rocm" name) discreteUnfree) "gpu-amd-modes: a discrete card must allow unfree ROCm packages";
            # The prefixes must reach the predicate as prefixes: rocminfo and
            # hipblas are separate packages, and an exact match would refuse them.
            assert lib.assertMsg (discrete.config.nixpkgs.config.allowUnfreePredicate {name = "rocminfo-6.4.3";}) "gpu-amd-modes: the predicate must allow rocminfo on a discrete card";
            assert lib.assertMsg (discrete.config.nixpkgs.config.allowUnfreePredicate {name = "hipblas-6.4.3";}) "gpu-amd-modes: the predicate must allow hipblas on a discrete card";
            assert lib.assertMsg (!(discrete.config.nixpkgs.config.allowUnfreePredicate {name = "steam-1.0";})) "gpu-amd-modes: the predicate must refuse packages nobody allowed";
              pkgs.runCommand "nixos-modules-gpu-amd-modes" {} "touch $out";

          hardware-laptop = let
            example = import ./tests/workstation-example.nix {
              inherit self nixpkgs;
              system = "x86_64-linux";
            };
            # The same module with the optional halves left at their defaults,
            # so the check proves they stay off rather than merely existing.
            bare = lib.nixosSystem {
              system = "x86_64-linux";
              modules = [
                self.nixosModules.hardwareLaptop
                (
                  {...}: {
                    boot.loader.grub.enable = false;
                    fileSystems."/".device = "laptop-fixture-root";
                    fileSystems."/".fsType = "ext4";
                    system.stateVersion = "25.05";

                    platformBlueprints.hardware.laptop.enable = true;
                  }
                )
              ];
            };
            exampleConfig = example.config;
            bareConfig = bare.config;
          in
            assert lib.assertMsg exampleConfig.services.power-profiles-daemon.enable "laptop must enable power-profiles-daemon";
            assert lib.assertMsg exampleConfig.services.fwupd.enable "laptop must enable fwupd";
            assert lib.assertMsg exampleConfig.hardware.sensor.iio.enable "convertible must enable the iio sensor";
            assert lib.assertMsg (exampleConfig.systemd.services ? laptop-charge-threshold) "batteryChargeThreshold must create the laptop-charge-threshold service";
            assert lib.assertMsg (builtins.elem "kvm-amd" exampleConfig.boot.kernelModules) "amdCpu must load kvm-amd";
            assert lib.assertMsg (builtins.elem "amd_pstate=active" exampleConfig.boot.kernelParams) "amdCpu must set amd_pstate=active";
            assert lib.assertMsg (!bareConfig.hardware.sensor.iio.enable) "laptop without convertible must leave the iio sensor off";
            assert lib.assertMsg (!(bareConfig.systemd.services ? laptop-charge-threshold)) "laptop without batteryChargeThreshold must not create laptop-charge-threshold";
              pkgs.runCommand "nixos-modules-hardware-laptop" {} "touch $out";

          desktop-gnome = let
            example = import ./tests/workstation-example.nix {
              inherit self nixpkgs;
              system = "x86_64-linux";
            };
            # The same modules with the parts the example leaves off turned on,
            # so the check proves the rescue service and the desktop preset
            # rather than only their defaults.
            rescue = lib.nixosSystem {
              system = "x86_64-linux";
              modules = [
                self.nixosModules.desktopGnome
                self.nixosModules.desktopTuning
                (
                  {...}: {
                    boot.loader.grub.enable = false;
                    fileSystems."/".device = "desktop-gnome-fixture-root";
                    fileSystems."/".fsType = "ext4";
                    system.stateVersion = "25.05";

                    platformBlueprints.desktop.gnome = {
                      enable = true;
                      displayRescue.enable = true;
                    };

                    platformBlueprints.desktop.tuning = {
                      enable = true;
                      preset = "desktop";
                    };
                  }
                )
              ];
            };
            exampleConfig = example.config;
            rescueConfig = rescue.config;
            # The desktop modules are generic: a gaming stack belongs to the
            # consumer, so none of these may arrive through them.
            gamingNames = [
              "steam"
              "gamescope"
              "gamemode"
              "lutris"
              "heroic"
              "mangohud"
            ];
            installedNames = map lib.getName exampleConfig.environment.systemPackages;
          in
            assert lib.assertMsg exampleConfig.services.desktopManager.gnome.enable "desktop-gnome: the example must enable GNOME";
            assert lib.assertMsg exampleConfig.services.displayManager.gdm.enable "desktop-gnome: the example must enable GDM";
            assert lib.assertMsg exampleConfig.services.pipewire.enable "desktop-gnome: the example must enable PipeWire";
            assert lib.assertMsg exampleConfig.networking.networkmanager.enable "desktop-gnome: the example must enable NetworkManager";
            assert lib.assertMsg exampleConfig.programs.appimage.binfmt "desktop-gnome: the example must register the AppImage binfmt";
            assert lib.assertMsg (!(exampleConfig.systemd.user.services ? "display-rescue")) "desktop-gnome: display rescue stays off unless a host asks for it";
            assert lib.assertMsg exampleConfig.zramSwap.enable "desktop-gnome: the example must enable zram";
            assert lib.assertMsg (!(lib.any (name: builtins.elem name installedNames) gamingNames)) "desktop-gnome: the desktop modules must not install a gaming package";
            assert lib.assertMsg (rescueConfig.systemd.user.services ? "display-rescue") "desktop-gnome: displayRescue must create the display-rescue user service";
            assert lib.assertMsg (lib.hasInfix "power_save=0" rescueConfig.boot.extraModprobeConfig) "desktop-gnome: the desktop preset must disable HDA power saving";
              pkgs.runCommand "nixos-modules-desktop-gnome" {} "touch $out";
        })
        // {
          module-fixture = pkgs.runCommand "nixos-modules-module-fixture" {} ''
            printf '%s\n' '${fixtureDrvPath}' > "$out"
          '';
          # An agent's join token reaches k3s through services.k3s.tokenFile, so
          # nixpkgs sees it (no "token ... should be set" warning) and passes
          # --token-file exactly once.
          k3s-agent-token = let
            agent = lib.nixosSystem {
              inherit system;
              modules = [
                self.nixosModules.k3s
                {
                  boot.loader.grub.enable = false;
                  fileSystems."/".device = "k3s-agent-fixture-root";
                  fileSystems."/".fsType = "ext4";
                  system.stateVersion = "25.05";
                  platformBlueprints.k3s = {
                    enable = true;
                    role = "agent";
                    apiServerEndpoint = "https://k3s-server.fixture:6443";
                    joinTokenFile = "/run/fixture/k3s/agent-token";
                  };
                }
              ];
            };
            cfg = agent.config;
            tokenWarnings = lib.filter (lib.hasInfix "token") cfg.warnings;
            tokenFlags = lib.filter (lib.hasPrefix "--token-file") cfg.services.k3s.extraFlags;
          in
            assert lib.assertMsg (cfg.services.k3s.tokenFile == "/run/fixture/k3s/agent-token") "the agent's join token must be services.k3s.tokenFile";
            assert lib.assertMsg (tokenFlags == []) "the agent must not pass --token-file as an extra flag too";
            assert lib.assertMsg (tokenWarnings == []) "an agent with a join token must not warn: ${lib.concatStringsSep "; " tokenWarnings}";
              pkgs.runCommand "nixos-modules-k3s-agent-token" {} "touch $out";
          # Requires= would let a tailscaled restart stop k3s and leave it stopped.
          k3s-soft-dependencies = let
            k3s = fixture.config.systemd.services.k3s;
          in
            assert lib.assertMsg (builtins.elem "network-online.target" k3s.wants) "k3s must Want its requiredServices";
            assert lib.assertMsg (!(builtins.elem "network-online.target" k3s.requires)) "k3s must not Require its requiredServices";
              pkgs.runCommand "nixos-modules-k3s-soft-dependencies" {} "touch $out";
        }
    );
  };
}
