{
  description = "Python devshell with packaged Polyscope";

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

      python = pkgs.python313;

      polyscope = python.pkgs.buildPythonPackage rec {
        pname = "polyscope";
        version = "2.6.1";
        format = "wheel";

        src = python.pkgs.fetchPypi {
          inherit pname version format;

          dist = "cp313";
          python = "cp313";
          abi = "cp313";
          platform = "manylinux_2_27_x86_64.manylinux_2_28_x86_64";

          hash = "sha256-mX0tnl6A6fK3PWn658RqMNBA0bNChF98Ozq+0ioYmuE=";
        };

        dependencies = with python.pkgs; [
          numpy
          typing-extensions
        ];

        doCheck = false;
        pythonImportsCheck = [];
      };

      pythonEnv = python.withPackages (ps: [
        ps.numpy
        ps.typing-extensions
        polyscope
      ]);
    in {
      devShells.default = pkgs.mkShell {
        packages =
          [
            pythonEnv
            pkgs.pkg-config
          ]
          ++ runtimeLibs;

        shellHook = ''
          export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath runtimeLibs}:$LD_LIBRARY_PATH
          echo "Python + packaged Polyscope shell"
          echo "Try: python run.py"
        '';
      };
    });
}
