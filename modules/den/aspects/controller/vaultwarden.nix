{
  den.aspects.controller.vaultwarden = {
    nixos = let
      address = "pw.richtman.au";
      secretsDir = "/var/lib/vaultwarden/secrets";
    in
      {
        host,
        config,
        lib,
        pkgs,
        ...
      }: {
        systemd.tmpfiles = {
          # Required for secret subdirectory
          settings.vaultwarden."${secretsDir}" = {
            d = {
              user = "root";
              group = "vaultwarden";
              mode = "0550";
            };
          };
        };
        # Ref: https://blog.ppb1701.com/self-hosting-vaultwarden-taking-back-password-management-part-8-of-building-a-resilient-home-serve
        services = let
          # Note: we don't use /tmp here cause on restore it's more intuitive to have it in the correct directory
          vwPath = "/var/lib/vaultwarden";
          dbBackupPath = "${vwPath}/db.sqlite3.backup";
          ssoSecretFile = "${secretsDir}/oidc_client_secret";
          adminTokenFile = "${secretsDir}/admin_token_hash";
        in {
          vaultwarden = {
            enable = true;
            domain = address;
            config = {
              # Ref: https://github.com/dani-garcia/vaultwarden/wiki/Configuration-overview
              SSO_ENABLED = true;
              SSO_ONLY = true;
              SSO_AUTHORITY = "${config.services.kanidm.server.settings.origin}/oauth2/openid/vaultwarden";
              SSO_CLIENT_ID = "vaultwarden";
              SSO_CLIENT_SECRET_FILE = ssoSecretFile;
              # Run `vaultwarden hash`
              ADMIN_TOKEN_FILE = adminTokenFile;
              DNS_PREFER_IPV6 = true;
              ROCKET_ADDRESS = "::";
            };
          };
          prometheus.scrapeConfigs = [
            {
              job_name = "vaultwarden";
              metrics_path = "/probe";
              params = {
                module = ["http_2xx"];
                target = ["localhost:8000"];
              };
              static_configs = [
                {
                  targets = ["localhost:${lib.toString config.services.prometheus.exporters.blackbox.port}"];
                }
              ];
              relabel_configs = host.promLocalHostRelabelConfigs;
              # TODO: Review
              # Ref: https://github.com/prometheus/blackbox_exporter#prometheus-configuration
            }
          ];
          restic.backups.vaultwarden = {
            initialize = true;
            user = "vaultwarden";
            # No stdout backup AFAICT, /proc/$$/fd/1 doesn't work either
            # Note: don't use `vaultwarden backup` cause it insists on inserting datetime into file name
            backupPrepareCommand = ''${lib.getExe pkgs.sqlite} ${vwPath}/db.sqlite3 ".backup ${dbBackupPath}" '';
            backupCleanupCommand = "rm -fr ${dbBackupPath}";
            # Ref: https://github.com/dani-garcia/vaultwarden/wiki/Backing-up-your-vault
            paths = [
              dbBackupPath
              "${vwPath}/attachments"
              "${vwPath}/sends"
              "${vwPath}/config.json"
              "${vwPath}/rsa_key.pem"
              adminTokenFile
              ssoSecretFile
            ];
            environmentFile = "/var/lib/restic/s3-servers-australia";
            extraBackupArgs = [
              "--tag vaultwarden"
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
          # TODO: use mkNetfilterRuleRouterOnly instead for HTTPS
          "ip6 saddr { ${host.net.ip6.prefixCIDR} } tcp dport 8000 accept comment \"Allow HTTP for Vaultwarden\""
        ];
      };
  };
}
