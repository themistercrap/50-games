{
  description = "50 terminal games in one repo: 30 written in Nix, 20 written in C";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      cGameNames = map
        (n: builtins.substring 0 (builtins.stringLength n - 2) n)
        (builtins.filter (n: builtins.match ".*\\.c" n != null)
          (builtins.attrNames (builtins.readDir ./c)));
    in {
      packages = forAllSystems (pkgs:
        let
          c-games = pkgs.stdenv.mkDerivation {
            pname = "c-games";
            version = "1.0.0";
            src = ./c;
            nativeBuildInputs = [ pkgs.gcc ];
            buildPhase = ''
              mkdir -p $out/bin
              for f in *.c; do
                gcc -O2 -std=c99 -Wall -Wextra -o "$out/bin/''${f%.c}" "$f"
              done
            '';
            installPhase = "true";
          };
        in {
          inherit c-games;
          default = c-games;
        });

      checks = forAllSystems (pkgs: {
        c-games = self.packages.${pkgs.system}.c-games;
        nix-games = pkgs.runCommand "check-nix-games" {
          nativeBuildInputs = [ pkgs.nix ];
        } ''
          export HOME=$TMPDIR
          export NIX_STATE_DIR=$TMPDIR/nix-state
          export NIX_LOG_DIR=$TMPDIR/nix-log
          mkdir -p "$NIX_STATE_DIR" "$NIX_LOG_DIR"
          nix-instantiate --eval --strict --json ${./nix}/check.nix > $out
        '';
      });

      apps = forAllSystems (pkgs:
        let c = self.packages.${pkgs.system}.c-games;
        in nixpkgs.lib.mapAttrs'
          (n: _: nixpkgs.lib.nameValuePair "c-${n}" {
            type = "app";
            program = "${c}/bin/${n}";
            meta.description = "Play the C game ${n}";
          })
          (nixpkgs.lib.genAttrs cGameNames (_: null)));
    };
}
