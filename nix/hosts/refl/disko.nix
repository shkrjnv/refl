# The provider shows the disk as /dev/vda. The firmware is legacy BIOS, so
# there is no ESP: a 1 MiB EF02 partition holds GRUB and the rest is ext4.
{ ... }:
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/vda";
    content = {
      type = "gpt";
      partitions = {
        bios = {
          size = "1M";
          type = "EF02";
          # The legacy-BIOS "required partition" attribute, as in disko's
          # gpt-bios-compat example.
          attributes = [ 0 ];
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  # BIOS GRUB. The GPT EF02 partition makes disko add this disk to
  # boot.loader.grub.devices itself; no ESP or systemd-boot is needed.
  boot.loader.grub.enable = true;
}
