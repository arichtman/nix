{
  devices = {
    # nodev = {
    #   "/tmp" = {
    #     fsType = "tmpfs";
    #     mountOptions = [
    #       "size=5G"
    #     ];
    #   };
    # };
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
                mountOptions = ["umask=0077 fmask=0077 dmask=0077"];
              };
            };
            primary = {
              size = "100%";
              content = {
                type = "lvm_pv";
                vg = "main";
              };
            };
          };
        };
      };
      data1 = {
        type = "disk";
        device = "/dev/disk/by-id/ata-ST1000DM010-2EP102_Z9ADPAK0";
        content = {
          type = "gpt";
          partitions = {
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "storage";
              };
            };
          };
          # type = "zfs";
          # pool = "storage";
        };
      };
      data2 = {
        type = "disk";
        device = "/dev/disk/by-id/ata-ST1000DM010-2EP102_Z9ALW800";
        content = {
          type = "gpt";
          partitions = {
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "storage";
              };
            };
          };
          # type = "zfs";
          # pool = "storage";
        };
      };
      # data3 = {
      #   type = "disk";
      #   device = "/dev/disk/by-id/ata-ST1000DM010-2EP102_Z9ANMWVY";
      #   content = {
      #     type = "gpt";
      #     partitions = {
      #       zfs = {
      #         size = "100%";
      #         content = {
      #           type = "zfs";
      #           pool = "storage";
      #         };
      #       };
      #     };
      #     # type = "zfs";
      #     # pool = "storage";
      #   };
      # };
    };
    lvm_vg = {
      main = {
        type = "lvm_vg";
        lvs = {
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
          # swap = {
          #   size = "10%";
          #   content = {
          #     type = "swap";
          #     discardPolicy = "both";
          #   };
          # };
          zcache = {
            size = "10%";
            content = {
              type = "filesystem";
              format = "zfs";
            };
          };
          zlog = {
            size = "5%";
            content = {
              type = "filesystem";
              format = "zfs";
            };
          };
          root = {
            size = "15%";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
    # Ref: https://github.com/nix-community/disko/blob/master/lib/types/zpool.nix
    # Ref: https://github.com/nix-community/disko/blob/master/example/zfs-with-vdevs.nix
    zpool = {
      storage = {
        type = "zpool";
        mode = {
          topology = {
            type = "topology";
            vdev = [
              {
                members = [
                  "data1"
                  "data2"
                  #"data3"
                ];
              }
            ];
            # TODO: figure out wiring in LVM rather than a disk
            # cache = ["cache"];
          };
        };
        rootFsOptions = {
          # Ref: https://blog.tiserbox.com/posts/2024-02-09-zfs-on-nix-os.html
          atime = "off";
          canmount = "off";
          compression = "lz4";
          dnodesize = "auto";
          mountpoint = "none";
          xattr = "sa";
        };
        datasets = {
          all = {
            type = "zfs_fs";
            options = {
              ashift = "12";
              # TODO: Invalid option?
              # autotrim = "on";
              mountpoint = "none";
            };
          };
        };
      };
    };
  };
}
