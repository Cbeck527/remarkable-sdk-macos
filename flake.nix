{
  description = "A workable reMarkable SDK experience on macOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          diagnosticsToolPath = lib.makeBinPath (
            with pkgs;
            [
              clang-tools
              cmake
              ninja
              pkg-config
              qt6.qtdeclarative
            ]
          );
          qtQmlImportPath = "${pkgs.qt6.qtdeclarative}/lib/qt-6/qml";
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              clang-tools
              cmake
              just
              ninja
              pkg-config
              qt6.qtbase
              qt6.qtdeclarative
            ];

            shellHook = ''
              export PATH="${diagnosticsToolPath}:$PATH"
              export QML_IMPORT_PATH="${qtQmlImportPath}"
              export QML2_IMPORT_PATH="${qtQmlImportPath}"
              export REMARKABLE_HOST_BUILD_DIR="build/host-diagnostics"
            '';
          };
        }
      );

      formatter = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        pkgs.writeShellApplication {
          name = "format";
          runtimeInputs = [ pkgs.nixfmt ];
          text = ''
            if [[ $# -eq 0 ]]; then
              exec nixfmt flake.nix
            fi

            exec nixfmt "$@"
          '';
        }
      );
    };
}
