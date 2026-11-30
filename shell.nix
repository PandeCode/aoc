{
  pkgs ? import <nixpkgs> { },
}:
pkgs.mkShell {
  packages = with pkgs; [
    zig_0_17
    zls_0_17
  ];
}
