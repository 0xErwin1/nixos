{ pkgs, ... }:
let
  # Blender with CUDA and OptiX for the GTX 1650 Ti. pkgsCuda.blender is the
  # variant cache.nixos-cuda.org builds (hosts/epsilon adds that cache);
  # blender.override { cudaSupport = true; } is a different derivation that
  # compiles from source.
  #
  # The laptop uses PRIME offload, so a plain launch lands on the Intel iGPU.
  # The wrapper sets the same variables as nvidia-offload, which keeps the
  # viewport and Cycles on the NVIDIA GPU from the launcher, a terminal, or the
  # Blender MCP alike.
  blenderNvidia = pkgs.symlinkJoin {
    name = "blender-nvidia-${pkgs.pkgsCuda.blender.version}";
    paths = [ pkgs.pkgsCuda.blender ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/blender \
        --set __NV_PRIME_RENDER_OFFLOAD 1 \
        --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
        --set __GLX_VENDOR_LIBRARY_NAME nvidia \
        --set __VK_LAYER_NV_optimus NVIDIA_only
    '';
  };
in
{
  home.packages = with pkgs; [
    #code-cursor
    discord
    mono
    open-pencil
    open-pencil-mcp
    telegram-desktop
    blenderNvidia
  ];
}
