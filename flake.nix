{
  description = "Flutter";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
        };

        # Convert pubspec.lock (YAML) to JSON at build time
        pubspecLockJson =
          pkgs.runCommand "pubspec-lock-json"
            {
              nativeBuildInputs = [ pkgs.yj ];
            }
            ''
              yj < ${./pubspec.lock} > $out
            '';
      in
      {
        packages.default = pkgs.flutter.buildFlutterApplication {
          pname = "flutter_reference_app";
          version = "1.0.0";

          src = ./.;

          # Specify the pubspec lock file
          pubspecLock = builtins.fromJSON (builtins.readFile pubspecLockJson);

          # Optional: Add any custom build inputs if needed
          # buildInputs = with pkgs; [ ];

          nativeBuildInputs = [ pkgs.pkg-config ];
          buildInputs = [
            pkgs.gtk3
            pkgs.glib
          ];
          
          meta = with pkgs.lib; {
            description = "A Flutter reference application";
            homepage = "https://github.com/your-username/flutter_reference_app";
            license = licenses.mit;
            platforms = [
              "x86_64-linux"
              "aarch64-linux"
            ];
          };
        };

        devShell =
          with pkgs;
          mkShell rec {
            buildInputs = [
              flutter
              jdk17
              pkg-config
              gtk3
            ];
          };
      }
    );
}
