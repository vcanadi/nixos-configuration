# Settings specific to this machine: desktop with an ASRock X570M Pro4
# (Ryzen 9 5900X, GTX 1060 6GB).
{ ... }:
{
  imports = [
    ./users.nix
    ./nvidia.nix
  ];

  # Installed in legacy BIOS mode (MBR disk, no EFI partition).
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
  };
}
