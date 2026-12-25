{
  description = "refl: English learning platform (Rust core + WASM, axum, Postgres, React, Nickel)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # The pilot host runs the latest stable branch; refl's own packages and
    # the content bundle keep coming from `self`, built with the unstable input.
    nixpkgs-host.url = "github:NixOS/nixpkgs/nixos-26.11";
    # nixos-unstable 26.11 removed the MinIO package and its NixOS module.
    # The S3 backup test pins this older stable only for the minio/mc binaries.
    nixpkgs-minio.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Declarative disk partitioning for the host; it evaluates with the host's
    # stable nixpkgs.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-host";
    };
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
    # Open English WordNet: the reference dictionary (THIRD_PARTY.md).
    wordnet = {
      url = "github:globalwordnet/english-wordnet/31eff7383c1e4e23e795047ee6ffa5299cc21155";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-host,
      nixpkgs-minio,
      disko,
      fenix,
      crane,
      wordnet,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});

      # The MinIO package in nixos-26.05 is marked insecure because upstream
      # stopped maintaining it. Only the S3 backup test uses it; permit it in
      # that package set alone.
      minioPackages =
        system:
        import nixpkgs-minio.outPath {
          inherit system;
          config.permittedInsecurePackages = [ "minio-2025-10-15T17-29-55Z" ];
        };

      # Rust version, components and targets come from rust-toolchain.toml.
      # sha256 pins the toolchain manifest; update it together with the channel.
      rustToolchain =
        system:
        fenix.packages.${system}.fromToolchainFile {
          file = ./rust-toolchain.toml;
          sha256 = "sha256-MFHoWVcPZKjFrLnQnodCXbUsfZcofGfo9tV9fTTvklg=";
        };

      cargo =
        system: pkgs:
        let
          inherit (pkgs) lib;
          craneLib = (crane.mkLib pkgs).overrideToolchain (_: rustToolchain system);
          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              (craneLib.fileset.commonCargoSources ./.)
              ./core-wasm
              ./core/clippy.toml
              ./tools/content-build/clippy.toml
              ./tools/sim/clippy.toml
              # content-build and book-build tests build the example content and
              # their fixtures; book-build also verifies the committed web books.
              ./content
              ./THIRD_PARTY.md
              ./tools/content-build/tests/fixtures
              ./tools/book-build/tests/fixtures
              # sqlx::migrate! embeds the migrations at compile time.
              ./server/migrations
              # migrations_lock checks every migration file against its hash.
              ./server/migrations.lock
              # content.rs embeds the SCOWL notice served with the lexicon.
              ./licenses
              # Committed TS bindings: the ts_bindings test checks they are current.
              # Generated wasm glue is ignored and must not enter the Nix source.
              ./web/src/generated/core
              # book-build's test compares the committed web books byte for byte.
              ./web/src/generated/books
            ];
          };
          commonArgs = {
            inherit src;
            pname = "refl";
            version = "0.0.0";
            strictDeps = true;
            cargoExtraArgs = "--locked --workspace --all-features";
            # content-build runs `nickel export`; the server tests start a throwaway
            # PostgreSQL cluster (initdb in $TMPDIR), not a system service.
            nativeBuildInputs = [
              pkgs.nickel
              pkgs.postgresql
            ];
            # The checker's lexicon is built from SCOWL (docs/02, THIRD_PARTY.md).
            REFL_SCOWL_DICT = "${pkgs.scowl}/share/dict";
          };
          cargoArtifacts = craneLib.buildDepsOnly commonArgs;
          # The web client's sources. Generated wasm glue is not taken from
          # the checkout: the build copies it in from the wasm-web derivation.
          webSrc = lib.fileset.toSource {
            root = ./web;
            fileset = lib.fileset.unions [
              ./web/package.json
              ./web/pnpm-lock.yaml
              ./web/pnpm-workspace.yaml
              ./web/index.html
              ./web/tsconfig.json
              ./web/vite.config.ts
              ./web/public
              ./web/src
              ./web/scripts
            ];
          };
          content-build = craneLib.buildPackage (
            commonArgs
            // {
              inherit cargoArtifacts;
              pname = "content-build";
              cargoExtraArgs = "--locked -p content-build";
              doCheck = false;
            }
          );
          dictionaryAudioRelease = "https://github.com/shkrjnv/refl/releases/download/dictionary-audio-1/dictionary-audio-1";
          word-import = craneLib.buildPackage (
            commonArgs
            // {
              inherit cargoArtifacts;
              pname = "word-import";
              cargoExtraArgs = "--locked -p word-import";
              doCheck = false;
            }
          );
        in
        rec {
          # Recorded by .github/workflows/dictionary-audio.yml; a gigabyte of
          # sound is kept in a release and not in git. The list goes into the
          # reference dictionary, the sounds are served by nginx.
          dictionaryAudioList = pkgs.fetchurl {
            url = "${dictionaryAudioRelease}.tsv";
            hash = "sha256-3rqWiJOBnGPNC+aVE/N40EBYZx/wXHTeWonl9D8awaA=";
          };
          dictionary-audio = pkgs.fetchzip {
            url = "${dictionaryAudioRelease}.tar";
            hash = "sha256-53lTyN/z8hWNJIOjeJifgHsCSO9UGrmG2sBSOLcl9Iw=";
          };
          # The reference dictionary as the web client loads it (docs/16).
          reference = pkgs.runCommand "refl-reference" { } ''
            ${word-import}/bin/word-import reference --wordnet ${wordnet}/src/yaml \
              --catalogue ${./data/words.tsv} --audio ${./content/audio/words.tsv} \
              --pronunciation ${./data/pronunciation.tsv} \
              --dictionary-audio ${dictionaryAudioList} --out $out
          '';
          fmt = craneLib.cargoFmt {
            inherit src;
            inherit (commonArgs) pname version;
          };
          clippy = craneLib.cargoClippy (
            commonArgs
            // {
              inherit cargoArtifacts;
              cargoClippyExtraArgs = "--all-targets -- -D warnings";
            }
          );
          test = craneLib.cargoTest (commonArgs // { inherit cargoArtifacts; });
          # The real content must pass every check; the bundle and report are the output.
          # `--locked`: the committed item-versions.lock must already hold every published item version.
          content = pkgs.runCommand "refl-content" { } ''
            mkdir -p $out
            ${content-build}/bin/content-build ${./content} --locked \
              --nickel ${pkgs.nickel}/bin/nickel \
              --scowl ${pkgs.scowl}/share/dict \
              --catalogue ${./data/words.tsv} \
              --out $out/bundle.json > $out/report.txt \
              || { cat $out/report.txt; exit 1; }
          '';
          # The core must build for the browser (no_std + alloc, default features).
          core-wasm32 = craneLib.mkCargoDerivation (
            commonArgs
            // {
              pnameSuffix = "-core-wasm32";
              cargoArtifacts = null;
              buildPhaseCargoCommand = "cargo build --locked --release -p refl-core --target wasm32-unknown-unknown";
              installPhaseCommand = "mkdir -p $out";
              doInstallCargoArtifacts = false;
            }
          );
          # The browser bridge, with wasm-bindgen exports, must build for the
          # same wasm32 target as refl-core itself.
          core-wasm-bridge = craneLib.mkCargoDerivation (
            commonArgs
            // {
              pnameSuffix = "-core-wasm-bridge";
              cargoArtifacts = null;
              buildPhaseCargoCommand = "cargo build --locked --release -p refl-core-wasm --target wasm32-unknown-unknown";
              installPhaseCommand = "mkdir -p $out";
              doInstallCargoArtifacts = false;
            }
          );
          # The learner-model fold and the session builder are bit-identical
          # native and in WASM: one generated log, folded by both builds, gives
          # one state hash (docs/03); three sessions planned on it give one
          # hash of every plan_issued and the last plan (docs/04).
          core-wasm-hash = craneLib.mkCargoDerivation (
            commonArgs
            // {
              pnameSuffix = "-core-wasm-hash";
              cargoArtifacts = null;
              nativeBuildInputs = commonArgs.nativeBuildInputs ++ [ pkgs.wasmtime ];
              buildPhaseCargoCommand = ''
                export HOME=$TMPDIR
                cargo build --locked --release -p refl-sim --bin fold-hash --bin plan-hash --target wasm32-wasip1
                cargo build --locked --release -p refl-sim --bin fold-hash --bin plan-hash
                native="$(target/release/fold-hash 20000 7)"
                wasm="$(wasmtime run target/wasm32-wasip1/release/fold-hash.wasm 20000 7)"
                echo "native: $native"
                echo "wasm:   $wasm"
                test "$native" = "$wasm"
                native="$(target/release/plan-hash)"
                wasm="$(wasmtime run target/wasm32-wasip1/release/plan-hash.wasm)"
                echo "native: $native"
                echo "wasm:   $wasm"
                test "$native" = "$wasm"
              '';
              installPhaseCommand = "mkdir -p $out";
              doInstallCargoArtifacts = false;
            }
          );
          server = craneLib.buildPackage (
            commonArgs
            // {
              inherit cargoArtifacts;
              pname = "refl-server";
              cargoExtraArgs = "--locked -p refl-server";
              doCheck = false;
              mainProgram = "refl-server";
              # Compiled into refl_build_info. It changes only this package,
              # not the shared dependency artifacts.
              REFL_GIT_REV = self.shortRev or self.dirtyShortRev or "unknown";
            }
          );
          # The browser bridge plus the JS glue and the wasm-opt pass of
          # `just wasm`. `check-wasm.mjs` rejects encodings stock browsers do
          # not support.
          wasm-web = craneLib.mkCargoDerivation (
            commonArgs
            // {
              pnameSuffix = "-wasm-web";
              cargoArtifacts = null;
              nativeBuildInputs = [
                pkgs.wasm-bindgen-cli
                pkgs.binaryen
                pkgs.nodejs
              ];
              buildPhaseCargoCommand = "cargo build --locked --profile wasm-release -p refl-core-wasm --target wasm32-unknown-unknown";
              installPhaseCommand = ''
                mkdir -p $out
                wasm-bindgen --target web --out-dir $out \
                  target/wasm32-unknown-unknown/wasm-release/refl_core_wasm.wasm
                wasm-opt --strip-debug --strip-producers --strip-target-features \
                  --mvp-features --enable-sign-ext --enable-mutable-globals \
                  --enable-nontrapping-float-to-int --enable-bulk-memory \
                  --enable-reference-types --enable-multivalue -Oz \
                  $out/refl_core_wasm_bg.wasm -o $out/refl_core_wasm_bg.opt.wasm
                mv $out/refl_core_wasm_bg.opt.wasm $out/refl_core_wasm_bg.wasm
                node ${./web/scripts/check-wasm.mjs} $out/refl_core_wasm_bg.wasm
              '';
              doInstallCargoArtifacts = false;
            }
          );
          # Static build of web/ (`pnpm build`). The output is the dist
          # directory served by nginx. The Telegram bot id and username are
          # public (the login widget shows them); Vite bakes them into the
          # bundle. Empty values leave the Telegram sign-in button off.
          mkReflWeb =
            {
              telegramBotId ? "",
              telegramBotUsername ? "",
            }:
            pkgs.stdenv.mkDerivation (
              {
                pname = "refl-web";
                version = "0.0.0";
                src = webSrc;
                nativeBuildInputs = [
                  pkgs.nodejs
                  pkgs.pnpm
                  pkgs.pnpmConfigHook
                  pkgs.writableTmpDirAsHomeHook
                ];
                pnpmDeps = pkgs.fetchPnpmDeps {
                  pname = "refl-web";
                  version = "0.0.0";
                  src = webSrc;
                  pnpm = pkgs.pnpm;
                  fetcherVersion = 4;
                  hash = "sha256-eRC3KH3reNbqgLuAjFOfV9bZnjPWct3frG8jvdQy7kw=";
                };
                buildPhase = ''
                  runHook preBuild
                  rm -rf src/generated/wasm
                  mkdir -p src/generated/wasm
                  cp -r ${wasm-web}/. src/generated/wasm/
                  mkdir -p public/reference
                  cp -r ${reference}/. public/reference/
                  mkdir -p public/audio
                  cp -r ${./content/audio/words} public/audio/words
                  pnpm build
                  runHook postBuild
                '';
                installPhase = ''
                  runHook preInstall
                  cp -r dist $out
                  runHook postInstall
                '';
              }
              // lib.optionalAttrs (telegramBotId != "") {
                VITE_TELEGRAM_BOT_ID = telegramBotId;
              }
              // lib.optionalAttrs (telegramBotUsername != "") {
                VITE_TELEGRAM_BOT_USERNAME = telegramBotUsername;
              }
            );
          web = mkReflWeb { };
        };
    in
    {
      devShells = forAllSystems (
        system: pkgs: {
          default = pkgs.mkShell {
            name = "refl";
            packages = [
              (rustToolchain system)
              pkgs.sqlx-cli
              pkgs.postgresql
              pkgs.nickel
              pkgs.nodejs
              pkgs.pnpm
              pkgs.just
              # Runs the wasm32-wasip1 fold for the native = WASM hash check.
              pkgs.wasmtime
              # Generates the JS glue for the browser bridge.
              pkgs.wasm-bindgen-cli
              # Strips debug sections so the browser wasm stays inside the
              # gzip budget.
              pkgs.binaryen
            ];
            # Stages 3-5 bring back: piper-tts (audio), languagetool and
            # hunspell (writing checks), ffmpeg/opus-tools (audio pipeline).

            DATABASE_URL = "postgres://refl@localhost/refl";
            REFL_SCOWL_DICT = "${pkgs.scowl}/share/dict";
          };
        }
      );

      packages = forAllSystems (
        system: pkgs:
        let
          artifacts = cargo system pkgs;
        in
        {
          default = artifacts.server;
          refl-server = artifacts.server;
          refl-web = artifacts.web;
          inherit (artifacts) reference dictionary-audio;
        }
      );

      nixosModules = {
        refl = import ./nix/module.nix { inherit self; };
        default = self.nixosModules.refl;
      };

      nixosConfigurations.staging = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          self.nixosModules.refl
          {
            services.refl = {
              enable = true;
              domain = "staging.example";
              bundle = (cargo "x86_64-linux" nixpkgs.legacyPackages.x86_64-linux).content + "/bundle.json";
            };
            security.acme.acceptTerms = true;
            # Build-only example: a fixed disk and a boot loader make the
            # toplevel evaluable; nothing here is meant to boot real hardware.
            fileSystems."/" = {
              device = "/dev/sda1";
              fsType = "ext4";
            };
            boot.loader.grub = {
              enable = true;
              devices = [ "/dev/sda" ];
            };
            system.stateVersion = "26.05";
          }
        ];
      };

      # The pilot host (nix/HOST.md is its runbook). The OS is built from the
      # stable nixpkgs-host; refl's server, web client and content bundle still
      # come from this flake.
      nixosConfigurations.refl = nixpkgs-host.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          mkReflWeb = (cargo "x86_64-linux" nixpkgs.legacyPackages.x86_64-linux).mkReflWeb;
        };
        modules = [
          disko.nixosModules.disko
          self.nixosModules.refl
          ./nix/hosts/refl
          {
            services.refl.bundle =
              (cargo "x86_64-linux" nixpkgs.legacyPackages.x86_64-linux).content + "/bundle.json";
          }
        ];
      };

      # Local CI: `nix flake check` runs fmt, clippy (-D warnings), all tests
      # (including the TS bindings freshness check), the wasm32 builds of the core and bridge,
      # the native = WASM learner-state hash, content-build on content/ and a
      # NixOS VM test of the full deployment. Database tests run against a
      # throwaway PostgreSQL started inside the test check.
      checks = forAllSystems (
        system: pkgs:
        let
          artifacts = cargo system pkgs;
        in
        pkgs.lib.removeAttrs artifacts [
          "server"
          "wasm-web"
          "web"
          "mkReflWeb"
        ]
        // {
          devShell = self.devShells.${system}.default;
          # The Telegram bot id and username are public and Vite bakes them
          # into the bundle. Build with a known pair and with the default
          # (empty) one; only the first may contain them.
          web-telegram =
            let
              telegram = artifacts.mkReflWeb {
                telegramBotId = "987654321";
                telegramBotUsername = "refl_telegram_check_bot";
              };
            in
            pkgs.runCommand "refl-web-telegram-check" { } ''
              grep -Rqs "987654321" ${telegram}
              grep -Rqs "refl_telegram_check_bot" ${telegram}
              if grep -Rqs "refl_telegram_check_bot" ${artifacts.web}; then
                echo "the default web build must not contain the Telegram username" >&2
                exit 1
              fi
              touch $out
            '';
          nixos-refl = import ./nix/tests/refl.nix {
            inherit pkgs self;
            content = artifacts.content;
          };
          nixos-refl-restore = import ./nix/tests/restore.nix {
            inherit pkgs self;
            content = artifacts.content;
          };
          nixos-refl-mail = import ./nix/tests/mail.nix {
            inherit pkgs self;
            content = artifacts.content;
          };
          nixos-refl-s3 = import ./nix/tests/s3.nix {
            inherit pkgs self;
            minioPkgs = minioPackages system;
            content = artifacts.content;
          };
        }
        // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
          # The pilot host's toplevel must keep evaluating and building after
          # module changes. A VM test would not cover the host-only settings
          # (disk, network, boot loader) without adding minutes to every run.
          host-refl = self.nixosConfigurations.refl.config.system.build.toplevel;
        }
      );

      formatter = forAllSystems (system: pkgs: pkgs.nixfmt);
    };
}
