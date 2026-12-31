{ pkgs, ... }:
{
  imports = [ ./users.nix ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";

  };


  # Windows keeps the hardware clock in local time.
  time.hardwareClockInLocalTime = true;
}
