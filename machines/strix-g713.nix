# Settings specific to this machine: ASUS ROG Strix G713PV
# (Ryzen 9 7845HX, Radeon 610M + RTX 4060 Laptop).
{ ... }:
{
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

  # Windows lives on the second NVMe disk (Patriot M.2 P300), with its own EFI
  # partition. HD1b is that partition's handle in the EDK2 UEFI shell (`map -c`),
  # matching PARTUUID 5e4d7885-1d7c-4d95-bb29-9b010b220484.
  boot.loader.systemd-boot.windows."patriot" = {
    title = "Windows";
    efiDeviceHandle = "HD1b";
  };

  # Windows keeps the hardware clock in local time.
  time.hardwareClockInLocalTime = true;
}
