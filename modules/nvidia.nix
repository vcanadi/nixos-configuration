{ config, lib, pkgs, ... }:
{
  # Proprietary NVIDIA driver (e.g. for CUDA), replacing nouveau.
  # Machine-specific parts (PRIME bus IDs, open vs closed modules) belong in
  # the machine's own nvidia.nix, which imports this file.
  services.xserver.videoDrivers = [ "nvidia" ]; # also selects the driver on Wayland
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    powerManagement.enable = true; # save/restore VRAM across suspend
  };

  # sway refuses to start while the proprietary NVIDIA module is loaded.
  # greetd runs sway directly, so it needs the flag too.
  programs.sway.extraOptions = [ "--unsupported-gpu" ];
  services.greetd.settings.default_session.command =
    lib.mkForce "${pkgs.sway}/bin/sway --unsupported-gpu";
}
