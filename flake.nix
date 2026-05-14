{
  description = "Python devshell with Polyscope";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    nixpkgs,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {inherit system;};

      runtimeLibs = with pkgs; [
        stdenv.cc.cc.lib # libstdc++.so.6

        libGL
        libglvnd
        glfw

        libX11
        libXcursor
        libXi
        libXrandr
        libXinerama
        libXxf86vm
      ];
    in {
      devShells.default = pkgs.mkShell {
        packages = with pkgs;
          [
            python313
            python313Packages.pip
            python313Packages.virtualenv
            python313Packages.numpy
            pkg-config
          ]
          ++ runtimeLibs;

        shellHook = ''
          export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath runtimeLibs}:$LD_LIBRARY_PATH
          echo "Python + Polyscope shell"
        '';
      };
    });
}
