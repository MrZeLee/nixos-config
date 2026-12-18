{
  callPackage,
  fetchFromGitHub,
}:
# Tag pinned to the Hyprland release it targets (0.57.2); bump both together.
let
  src = fetchFromGitHub {
    owner = "gfhdhytghd";
    repo = "HyprCapture";
    rev = "v0.7.0-v0.57.2";
    hash = "sha256-Fbun32pheHMMLCMpRSaB+eU2dAx8m0OhJFbGeYylilI=";
  };
in
# ponytail: upstream's own derivation (import-from-derivation); since 0.7 it
# needs OpenCV, ultrahdr and a TFLite build that would be a lot to mirror here.
callPackage "${src}/nix/package.nix" { inherit src; }
