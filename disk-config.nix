{
  disko.devices = {
    disk = {
      system = {
        device = "/dev/disk/by-id/wwn-0x500a0751e4f3c62b";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "1M";
              type = "EF02"; # for grub MBR
            };
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = ["umask=0077"];
              };
            };
            logs = {
              size = "5%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/log";
              };
            };
            store = {
              size = "30%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/nix/store";
              };
            };
            apps = {
              size = "30%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/lib";
              };
            };
            root = {
              size = "25%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
      # one = {
      #   type = "disk";
      #   device = "/dev/disk/by-diskseq/1";
      #   content = {

      #   }
      # }
    };
    nodev = {
      "/tmp" = {
        fsType = "tmpfs";
        mountOptions = [
          "size=5G"
        ];
      };
    };
  };
}
