{
  den,
  inputs,
  lib,
  ...
}: {
  den.aspects.fat-controller = {
    # TODO: k8s.debugTools seemingly not applied
    includes = [
      den.aspects.physical-node
      den.aspects.labNode
      den.aspects.k8s.masterNode
      den.aspects.controller
    ];
    nixos = {
      pkgs,
      config,
      ...
    }: let
      # Ref: https://wiki.nixos.org/wiki/ZFS
      zfsCompatibleKernelPackages =
        lib.filterAttrs (
          name: kernelPackages:
            (builtins.match "linux_[0-9]+_[0-9]+" name)
            != null
            && (builtins.tryEval kernelPackages).success
            && (!kernelPackages.${config.boot.zfs.package.kernelModuleAttribute}.meta.broken)
        )
        pkgs.linuxKernel.packages;
      latestKernelPackage = lib.last (
        lib.sort (a: b: (lib.versionOlder a.kernel.version b.kernel.version)) (
          builtins.attrValues zfsCompatibleKernelPackages
        )
      );
    in {
      imports = [inputs.disko.nixosModules.disko];
      disko = import ./_disko.nix;
      # disko.devices = {};
      boot = {
        # TODO: I think nixos comes with zfs anyhow so can remove
        supportedFilesystems = ["zfs" "vfat"];
        # TODO: Hope this doesn't clash with physicalNode
        kernelModules = ["kvm-amd"];
        kernelPackages = latestKernelPackage;
        # kernelPackages = pkgs.linuxPackages_latest;
        initrd = {
          supportedFilesystems = ["zfs" "vfat"];
          # TODO: fold into physical node aspect?
          availableKernelModules = ["ehci_pci"];
        };
      };
      networking.hostId = "91f5c9b7"; # Required for ZFS support
      # Enable WoL both interfaces
      networking.interfaces.enp2s0f0.wakeOnLan.enable = true;
      networking.interfaces.enp2s0f1.wakeOnLan.enable = true;

      hardware.cpu.amd.updateMicrocode = lib.mkDefault true;
      # This option defines the first version of NixOS you have installed on this particular machine,
      # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
      #
      # Most users should NEVER change this value after the initial install, for any reason,
      # even if you've upgraded your system to a new NixOS release.
      #
      # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
      # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
      # to actually do that.
      #
      # This value being lower than the current NixOS release does NOT mean your system is
      # out of date, out of support, or vulnerable.
      #
      # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
      # and migrated your data accordingly.
      #
      # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
      system.stateVersion = lib.mkForce "26.11"; # Did you read the comment?
      # Note: since all the other nodes are the same, until we do a full reinstall this is marginally less code than setting the stateVersion in each node's aspect
    };
  };
}
