{
  description = "Japanese statutory period and tax computation with Lean 4 proofs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    leankeel = {
      url = "github:conao3/rust-leankeel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        { pkgs, system, ... }:
        let
          expectedToolchain = "leanprover/lean4:v${pkgs.lean4.version}\n";
          actualToolchain = builtins.readFile (./. + "/lean-toolchain");
        in
        {
          packages.default =
            assert pkgs.lib.assertMsg (actualToolchain == expectedToolchain)
              "lean-toolchain (${pkgs.lib.removeSuffix "\n" actualToolchain}) does not match pkgs.lean4 (${pkgs.lean4.version})";
            pkgs.stdenv.mkDerivation {
              pname = "ritsuryo";
              version = "0.5.1";
              src = pkgs.lib.fileset.toSource {
                root = ./.;
                fileset = pkgs.lib.fileset.unions [
                  ./lakefile.toml
                  ./lake-manifest.json
                  ./lean-toolchain
                  ./Main.lean
                  ./Ritsuryo.lean
                  ./Ritsuryo
                ];
              };
              nativeBuildInputs = [ pkgs.lean4 ];
              buildPhase = ''
                runHook preBuild
                export HOME="$TMPDIR"
                lake build ritsuryo
                runHook postBuild
              '';
              installPhase = ''
                runHook preInstall
                install -Dm755 .lake/build/bin/ritsuryo "$out/bin/ritsuryo"
                runHook postInstall
              '';
              meta = {
                description = "Japanese statutory period and tax computation with Lean 4 proofs";
                homepage = "https://github.com/conao3/lean-ritsuryo";
                license = pkgs.lib.licenses.asl20;
                mainProgram = "ritsuryo";
                platforms = pkgs.lib.platforms.unix;
              };
            };

          devShells.default =
            assert pkgs.lib.assertMsg (actualToolchain == expectedToolchain)
              "lean-toolchain (${pkgs.lib.removeSuffix "\n" actualToolchain}) does not match pkgs.lean4 (${pkgs.lean4.version})";
            pkgs.mkShell {
              packages =
                with pkgs;
                [
                  lean4
                  gnumake
                  diffutils
                  hyperfine
                  python3
                ]
                ++ lib.optionals (builtins.hasAttr system inputs.leankeel.packages) [
                  (inputs.leankeel.packages.${system}.default.overrideAttrs { doCheck = false; })
                ];
            };

          treefmt.programs = {
            nixfmt.enable = true;
            ruff-check.enable = true;
            ruff-format.enable = true;
          };
        };
    };
}
