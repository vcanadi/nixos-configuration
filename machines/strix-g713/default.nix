# Settings specific to this machine: ASUS ROG Strix G713PV
# (Ryzen 9 7845HX, Radeon 610M + RTX 4060 Laptop).
{ pkgs, ... }:
{
  imports = [ ./users.nix ];

  # AMD audio coprocessor (1022:15e2) and HD Audio controller (1022:15e3) share
  # firmware power gating; resuming them in parallel after s2idle hangs the HDA
  # controller ("CORB reset timeout, CORBRP = 65535", no sound until reboot).
  # Make them suspend/resume sequentially, as the upstream PCI quirk does:
  # https://patchew.org/linux/20260606204547.11945-1-david.glushkov@sntiq.com/
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{device}=="0x15e2|0x15e3", ATTR{power/async}="disabled"

    # The ASMedia USB controller behind the USB-C port doesn't wake from runtime
    # suspend when something is plugged in: the port sees a partner, but the
    # device never enumerates (e.g. USB-C headphones). Keep it powered.
    ACTION=="add|change", SUBSYSTEM=="pci", ATTR{vendor}=="0x1b21", ATTR{device}=="0x242c", ATTR{power/control}="on"
  '';

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # Windows lives on the second NVMe disk (Patriot M.2 P300), with its own EFI
  # partition. HD1b is that partition's handle in the EDK2 UEFI shell (`map -c`),
  # matching PARTUUID 5e4d7885-1d7c-4d95-bb29-9b010b220484.
  # Not using boot.loader.systemd-boot.windows: it passes "HD1b:EFI\..." without
  # the leading backslash, and Windows Boot Manager then looks for \BCD instead of
  # \EFI\Microsoft\Boot\BCD (error 0xc0000098). Same entry, with the full path:
  boot.loader.systemd-boot = {
    extraFiles."efi/windows/shell.efi" = "${pkgs.edk2-uefi-shell}/shell.efi";
    extraEntries."windows_patriot.conf" = ''
      title Windows
      efi /efi/windows/shell.efi
      options -nointerrupt -nomap -noversion HD1b:\EFI\Microsoft\Boot\bootmgfw.efi
      sort-key o_windows_patriot
    '';
  };

  # Windows keeps the hardware clock in local time.
  time.hardwareClockInLocalTime = true;
}
