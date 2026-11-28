{
  lib,
  utils,
  ...
}: let
  btrfsDevice = "/dev/mapper/nixos";
  btrfsDeviceUnit = "${utils.escapeSystemdPath btrfsDevice}.device";
in {
  boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod"];
  boot.initrd.kernelModules = [];
  boot.kernelModules = ["kvm-amd"];
  boot.extraModulePackages = [];

  boot.initrd.luks.devices."nixos".device = "/dev/disk/by-label/nixos-luks";

  boot.initrd.systemd.services.wipe-root = {
    unitConfig.DefaultDependencies = false;
    serviceConfig.Type = "oneshot";
    wantedBy = ["initrd.target"];
    before = ["sysroot.mount"];
    requires = [btrfsDeviceUnit];
    after = [btrfsDeviceUnit "local-fs-pre.target"];

    script = ''
      mkdir -p /btrfs_tmp
      mount -o subvolid=5 ${btrfsDevice} /btrfs_tmp
      trap 'umount /btrfs_tmp' EXIT

      if [[ -e /btrfs_tmp/root ]]; then
        mkdir -p /btrfs_tmp/old_roots
        timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/root)" "+%Y-%m-%d_%H:%M:%S")
        mv /btrfs_tmp/root "/btrfs_tmp/old_roots/$timestamp"
      fi

      cutoff=$(date --date="30 days ago" +%s)
      for old in /btrfs_tmp/old_roots/*; do
        [[ -d $old ]] || continue
        if (( $(stat -c %Y "$old") < cutoff )); then
          btrfs subvolume delete --recursive "$old"
        fi
      done

      btrfs subvolume create /btrfs_tmp/root
    '';
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      options = ["subvol=root" "compress=zstd" "noatime"];
    };

    "/nix" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      options = ["subvol=nix" "compress=zstd" "noatime"];
    };

    "/persist" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "btrfs";
      options = ["subvol=persist" "compress=zstd" "noatime"];
      neededForBoot = true;
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
      options = ["fmask=0022" "dmask=0022"];
    };

    "/mnt/storage" = {
      device = "/dev/disk/by-label/storage";
      fsType = "btrfs";
      options = ["compress=zstd" "noatime" "nofail"];
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "lz4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
