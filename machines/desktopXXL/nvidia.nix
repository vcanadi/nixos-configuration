# NVIDIA RTX 4060 Laptop on this machine, with PRIME offload: the AMD iGPU keeps
# driving the screen and sway; the NVIDIA GPU powers down when idle and only
# wakes for CUDA / `nvidia-offload <app>`.
{ ... }:
{
  imports = [ ../../modules/nvidia.nix ];

  hardware.nvidia = {
    open = true;                    # open kernel modules: RTX 20xx and newer
    powerManagement.finegrained = true; # power the GPU off when nothing uses it
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;    # provides `nvidia-offload`
      };
      # From `lspci`: 09:00.0 Radeon 610M, 01:00.0 RTX 4060
      amdgpuBusId = "PCI:9:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
