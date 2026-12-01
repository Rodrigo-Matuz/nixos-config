{ config, lib, pkgs, ... }:

let
  # Every data drive is NTFS and owned by the main user. `nofail` lets boot
  # continue when a drive is unplugged, and the device timeout stops systemd
  # from waiting 90 s for it.
  ntfs = uuid: {
    device = "/dev/disk/by-uuid/${uuid}";
    fsType = "ntfs3";
    options = [
      "nofail"
      "x-systemd.device-timeout=10s"
      "uid=1000"
      "gid=100"
      "umask=022"
      "rw"
    ];
  };
in
{
  fileSystems."/mnt/workspace_linux" = ntfs "FC44C33B44C2F802";
  fileSystems."/mnt/playground_steam" = ntfs "48FA5502FA54EDA6";
  fileSystems."/mnt/storage_hd" = ntfs "107AE5287AE50AF4";
  fileSystems."/mnt/modplace_ssd" = ntfs "F482388E82385778";
  fileSystems."/mnt/nvme_windows" = ntfs "BECCEE0ECCEDC0AF";

  # The NTFS metadata for this directory can preserve a read-only mode (555)
  # even though the volume itself is mounted read-write. Keep OBS's recording
  # destination writable after every boot/remount.
  systemd.services.storage-hd-obs-permissions = {
    description = "Make the OBS recording directory writable";
    wantedBy = [ "multi-user.target" ];
    after = [ "mnt-storage_hd.mount" ];
    # `wants` + a mount-point condition: an unplugged drive must not fail boot.
    wants = [ "mnt-storage_hd.mount" ];
    unitConfig.ConditionPathIsMountPoint = "/mnt/storage_hd";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${pkgs.coreutils}/bin/chmod 0755 "/mnt/storage_hd/OBS Videos"
    '';
  };
}
