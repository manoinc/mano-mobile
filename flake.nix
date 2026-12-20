{
  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
        };
      };
      androidComposition = pkgs.androidenv.composeAndroidPackages {
        includeNDK = true;
        ndkVersions = [ "28.2.13676358" ];
        cmakeVersions = [ "3.22.1" "latest" ];
        buildToolsVersions = [ "36.0.0" "37.0.0" ];
        platformVersions = [ "34" "35" "36" "37.0" "37.2" ];
      };
      androidSdk = androidComposition.androidsdk;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
        JAVA_HOME = "${pkgs.jdk17}/lib/openjdk";
        packages = with pkgs; [
          androidSdk
          dart
          flutter
          jdk17
        ];
        shellHook = ''
          # Gradle 9 needs writable project dirs; the nix store is read-only.
          export FLUTTER_ROOT="''${XDG_CACHE_HOME:-$HOME/.cache}/mano/$(basename "${pkgs.flutter}")"
          if [ ! -x "$FLUTTER_ROOT/bin/flutter" ]; then
            rm -rf "$FLUTTER_ROOT"
            mkdir -p "$(dirname "$FLUTTER_ROOT")"
            cp -r --preserve=mode "${pkgs.flutter}" "$FLUTTER_ROOT"
            chmod -R u+w "$FLUTTER_ROOT"
          fi
          export PATH="$FLUTTER_ROOT/bin:$PATH"
        '';
      };
    };
}
