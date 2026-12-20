{
  den.aspects.controller.restic = {
    nixos.services.restic.backups.prune = {
      # AWS_ACCESS_KEY_ID=restic-fat-controller
      # AWS_SECRET_ACCESS_KEY=0000000000000000000000000000000000000000
      # RESTIC_PASSWORD=a0a0aa00-000a-000a-aa0a-00000aa00000
      environmentFile = "/var/lib/restic/s3-servers-australia";
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 1"
        "--group-by tags"
      ];
      repository = "s3:https://s3.si.servercontrol.com.au/backups";
    };
  };
}
