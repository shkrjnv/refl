# QEMU/KVM guest hardware. The provider boots the disk through legacy BIOS;
# disko.nix writes the EF02 BIOS boot partition and installs GRUB.
{ modulesPath, ... }:
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  # The profile brings the virtio drivers. Name the ones needed to find the
  # root disk and the network in the initrd explicitly, so a minimal custom
  # initrd still boots.
  boot.initrd.availableKernelModules = [
    "virtio"
    "virtio_pci"
    "virtio_blk"
    "virtio_scsi"
    "virtio_net"
    "9p"
    "9pnet_virtio"
    "sd_mod"
    "sr_mod"
  ];
}
