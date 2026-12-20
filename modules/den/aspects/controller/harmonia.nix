{
  den.aspects.controller.harmonia = {
    nixos = {
      lib,
      host,
      ...
    }: {
      services = let
        publicKeyFile = "/var/lib/harmonia/cache-public-key.pem";
        privateKeyFile = "/var/lib/harmonia/cache-private-key.pem";
      in {
        harmonia = {
          cache = {
            enable = true;
            # nix-store --generate-binary-cache-key fat-controller.systems.richtman.au /var/lib/harmonia/cache-private-key.pem /var/lib/harmonia/cache-public-key.pem
            # Will need to update the Nix public key in binCacheConsumers `substituters`
            signKeyPaths = [privateKeyFile];
          };
          daemon = {
            enable = true;
          };
        };
        prometheus.scrapeConfigs = [
          (host.mkLocalScrapeConfig "harmonia" 5000)
        ];
        restic.backups.harmonia = {
          initialize = true;
          user = "harmonia";
          paths = [
            privateKeyFile
            publicKeyFile
          ];
          environmentFile = "/var/lib/restic/s3-servers-australia";
          extraBackupArgs = [
            "--tag harmonia"
            "--tag subsoil"
          ];
          timerConfig = {
            OnCalendar = "15:00";
            Persistent = true;
            RandomizedDelaySec = "15m";
          };
          repository = "s3:https://s3.si.servercontrol.com.au/backups";
        };
      };
      networking.firewall.extraInputRules = lib.concatStringsSep "\n" [
        "ip6 saddr { ${host.net.ip6.ulaCIDR}, ${host.net.ip6.prefixCIDR} } tcp dport 5000 accept comment \"Allow HTTP for Harmonia\""
      ];
    };
  };
  # Note: if the substituters cache breaks you may need to work around it
  # Ref: https://github.com/NixOS/nix/issues/8271#issuecomment-2870219149
}
