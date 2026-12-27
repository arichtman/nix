{
  den.aspects.controller.kanidm = {
    nixos = {
      host,
      pkgs,
      lib,
      config,
      ...
    }: let
      # Going to be string-interpolated anyways so no benefit for int
      kanidmPort = "8443";
    in rec {
      services = let
        tlsCertChainFilePath = "/var/lib/kanidm/cert.pem";
        tlsKeyFilePath = "/var/lib/kanidm/key.pem";
      in {
        kanidm = rec {
          # enablePam = true;
          unix.settings.kanidm = {
            pam_allowed_login_groups = ["all_access"];
          };
          client.enable = true;
          package = pkgs.kanidm_1_12;
          server.enable = true;
          server.settings = rec {
            origin = "https://${domain}";
            domain = "id.richtman.au";
            bindaddress = "[::]:${kanidmPort}";
            ldapbindaddress = "[::]:3636";
            http_client_address_info = {
              x-forward-for = [host.net.ip6.routerGlobalUnicastAddress];
            };
            # Export spans to Tempo
            # TODO: Figure out why it's not logging or CLI working locally with this on
            # otel_grpc_endpoint = "http://localhost:4317";
            tls_chain = tlsCertChainFilePath;
            tls_key = tlsKeyFilePath;
          };

          client.settings = {
            uri = server.settings.domain;
          };
          # TODO: Was causing service startup failures, 403 denial on attempting to modify this user, specifically legal name.
          # I think it's to do with idm_admin not being allowed to modify certain fields?
          provision = {
            enable = false;
            persons = {
              arichtman = {
                mailAddresses = ["ariel@richtman.au"];
                legalName = "Richtman, Ariel";
                displayName = "Ariel";
              };
            };
          };
        };
        prometheus.scrapeConfigs = [
          {
            job_name = "kanidm";
            metrics_path = "/probe";
            params = {
              module = ["http_2xx"];
              # Ref: https://github.com/kanidm/kanidm/issues/216
              target = ["https://localhost:${kanidmPort}/status"];
            };
            static_configs = [
              {
                # TODO: Wire in port directly?
                targets = ["localhost:${lib.toString 9115}"];
              }
            ];
          }
        ];
        restic.backups.kanidm = let
          backupFile = "/var/lib/kanidm/backup.gz";
        in {
          initialize = true;
          user = "kanidm";
          backupPrepareCommand = "${services.kanidm.package}/bin/kanidmd database backup ${backupFile}";
          backupCleanupCommand = "rm -fr ${backupFile}";
          # Pull config file location from systemd unit definition, then extract the backup, should yield JSON
          # kanidmd database restore -c $CONFIG_FILE $BACKUP_JSON
          paths = [
            backupFile
            # DB file backup isn't strictly necessary but this is a pretty critical service and it's small
            # If the db file restore works no need to import the JSON (using kanidmd cli)
            config.services.kanidm.server.settings.db_path
            # Note: could really just generate a fresh one but this is easier on restore
            tlsCertChainFilePath
            tlsKeyFilePath
          ];
          environmentFile = "/var/lib/restic/s3-servers-australia";
          extraBackupArgs = [
            "--tag kanidm"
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
        "ip6 saddr { ${host.net.ip6.prefixCIDR} } tcp dport ${kanidmPort} accept comment \"Allow HTTPS for auth\""
        "ip6 saddr { ${host.net.ip6.prefixCIDR} } tcp dport 3636 accept comment \"Allow LDAP\""
      ];
      # Ref: https://git.dblsaiko.net/systems/tree/configurations/vineta/kanidm.nix
      systemd.services.kanidm = {
        serviceConfig = {
          # move /var/lib/kanidm from RO to RW
          BindReadOnlyPaths = lib.mkForce [
            "/nix/store"
            "/run/systemd/notify"
            "-/etc/resolv.conf"
            "-/etc/nsswitch.conf"
            "-/etc/hosts"
            "-/etc/localtime"
          ];
          BindPaths = [
            "/var/lib/kanidm"
          ];
        };
      };
    };
  };
}
