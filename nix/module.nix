# NixOS module for a refl deployment: PostgreSQL, the server, and nginx
# serving the static web client. Secrets never enter the Nix store: only
# `environmentFile` (a runtime path) carries them.
{
  self,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.refl;
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    optional
    optionalAttrs
    types
    ;

  # The local PostgreSQL is reachable only over the Unix socket. The service
  # user and the database role share the name `refl`, so peer authentication
  # needs no password anywhere.
  localDatabaseUrl = "postgres:///?host=/run/postgresql&user=refl&dbname=refl";

  # `import-bundle` also runs the migrations. The roles and the database are
  # created by PostgreSQL's ensure-users step after the server has signalled
  # readiness, so retry briefly instead of failing the whole start on the
  # first race.
  importBundle = pkgs.writeShellScript "refl-import-bundle" ''
    set -eu
    for ((attempt = 1; attempt <= 60; attempt++)); do
      if ${cfg.package}/bin/refl-server import-bundle ${cfg.bundle}; then
        exit 0
      fi
      ${pkgs.coreutils}/bin/sleep 1
    done
    echo "refl: import-bundle did not succeed within 60 seconds" >&2
    exit 1
  '';
in
{
  options.services.refl = {
    enable = mkEnableOption "refl";

    package = mkOption {
      type = types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.refl-server;
      defaultText = lib.literalExpression "self.packages.\${system}.refl-server";
      description = "The refl-server package.";
    };

    webPackage = mkOption {
      type = types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.refl-web;
      defaultText = lib.literalExpression "self.packages.\${system}.refl-web";
      description = "The built static web client (a directory with index.html).";
    };

    domain = mkOption {
      type = types.str;
      example = "refl.example";
      description = "The DNS name nginx serves and ACME issues a certificate for.";
    };

    bindAddr = mkOption {
      type = types.str;
      default = "127.0.0.1:3000";
      description = "The address refl-server listens on.";
    };

    environmentFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/run/secrets/refl.env";
      description = ''
        Runtime path to a systemd EnvironmentFile with secrets
        (`TELEGRAM_BOT_TOKEN`, SMTP credentials, ...). It is read by systemd
        before the sandbox is applied and is never copied into the Nix store.
      '';
    };

    registrationMode = mkOption {
      type = types.enum [
        "closed"
        "open"
      ];
      default = "closed";
      description = "Whether new accounts need an invite (closed) or not (open).";
    };

    bundle = mkOption {
      type = types.path;
      description = ''
        Path to the content bundle imported by `refl-server import-bundle` in
        ExecStartPre. A sibling `lexicon-<version>.txt` is imported too when it
        exists (content-build writes both).
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Open ports 80 and 443 in the firewall.";
    };

    database.createLocally = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Run a local PostgreSQL with a `refl` role and database and connect over
        the Unix socket with peer authentication. With `false`, put a
        `DATABASE_URL` in `environmentFile`.
      '';
    };

    nginx.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Serve the web client and proxy the API through nginx.";
    };

    nginx.enableACME = mkOption {
      type = types.bool;
      default = true;
      description = "Issue and renew a Let's Encrypt certificate (needs security.acme.acceptTerms).";
    };

    nginx.forceSSL = mkOption {
      type = types.bool;
      default = true;
      description = "Redirect HTTP to HTTPS.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.database.createLocally || cfg.environmentFile != null;
        message = ''
          services.refl.database.createLocally is false, so a DATABASE_URL must
          come from services.refl.environmentFile.
        '';
      }
    ];

    users.users.refl = {
      isSystemUser = true;
      group = "refl";
      description = "refl server";
    };
    users.groups.refl = { };

    services.postgresql = mkIf cfg.database.createLocally {
      enable = true;
      ensureDatabases = [ "refl" ];
      ensureUsers = [
        {
          name = "refl";
          ensureDBOwnership = true;
          # The first migration creates the refl_app and refl_erasure roles.
          ensureClauses = {
            createrole = true;
          };
        }
      ];
    };

    services.nginx = mkIf cfg.nginx.enable {
      enable = true;
      recommendedProxySettings = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      virtualHosts.${cfg.domain} = {
        root = cfg.webPackage;
        enableACME = cfg.nginx.enableACME;
        forceSSL = cfg.nginx.forceSSL;
        locations = {
          "/v1/" = {
            proxyPass = "http://${cfg.bindAddr}";
          };
          "= /health" = {
            proxyPass = "http://${cfg.bindAddr}";
          };
          # Vite fingerprints everything under assets/, so it never changes
          # under one name. index.html and the service worker must be
          # revalidated on every visit.
          "/assets/" = {
            extraConfig = ''
              add_header Cache-Control "public, max-age=31536000, immutable";
              try_files $uri =404;
            '';
          };
          "= /index.html" = {
            extraConfig = ''
              add_header Cache-Control "no-cache";
            '';
          };
          "= /sw.js" = {
            extraConfig = ''
              add_header Cache-Control "no-store";
            '';
          };
          "/" = {
            tryFiles = "$uri $uri/ /index.html";
          };
        };
      };
    };

    networking.firewall.allowedTCPPorts = mkIf (cfg.nginx.enable && cfg.openFirewall) [
      80
      443
    ];

    systemd.services.refl-server = {
      description = "refl server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ] ++ optional cfg.database.createLocally "postgresql.service";
      requires = optional cfg.database.createLocally "postgresql.service";
      environment = {
        BIND_ADDR = cfg.bindAddr;
        REGISTRATION_MODE = cfg.registrationMode;
      }
      // optionalAttrs cfg.database.createLocally {
        DATABASE_URL = localDatabaseUrl;
      };
      serviceConfig = {
        User = "refl";
        Group = "refl";
        EnvironmentFile = optional (cfg.environmentFile != null) cfg.environmentFile;
        ExecStartPre = importBundle;
        ExecStart = "${cfg.package}/bin/refl-server serve";
        Restart = "on-failure";
        RestartSec = 5;

        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        SystemCallArchitectures = "native";
        CapabilityBoundingSet = "";
        AmbientCapabilities = [ ];
        UMask = "0077";
      };
    };
  };
}
