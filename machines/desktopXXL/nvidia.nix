# NVIDIA GTX 1060 6GB (Pascal, 10de:1c03): the only GPU in this machine, so it
# drives the screen directly (no PRIME offload).
{ config, lib, ... }:
{
  imports = [ ../../modules/nvidia.nix ];

  hardware.nvidia = {
    # 580 is the last driver branch that supports Pascal; `stable` is newer.
    package = lib.mkForce config.boot.kernelPackages.nvidiaPackages.legacy_580;
    open = false; # the open kernel modules need RTX 20xx / GTX 16xx or newer
  };
}
