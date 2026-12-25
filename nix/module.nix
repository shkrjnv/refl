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
    optionalString
    types
    ;

  signInLocation = {
    proxyPass = "http://${cfg.bindAddr}";
    extraConfig = "limit_req zone=refl_auth burst=5 nodelay;";
  };

  # The local PostgreSQL is reachable only over the Unix socket. The service
  # user and the database role share the name `refl`, so peer authentication
  # needs no password anywhere.
  localDatabaseUrl = "postgres:///?host=/run/postgresql&user=refl&dbname=refl";

  # The environment shared by the server unit and the operator command.
  serverEnvironment = {
    BIND_ADDR = cfg.bindAddr;
    REGISTRATION_MODE = cfg.registrationMode;
    LOG_FORMAT = cfg.logFormat;
    METRICS_ADDR = cfg.metricsAddr;
  }
  // optionalAttrs cfg.database.createLocally {
    DATABASE_URL = localDatabaseUrl;
  }
  // optionalAttrs (cfg.smtp.from != null) {
    SMTP_FROM = cfg.smtp.from;
  };

  # `refl-login-code <email>` issues a sign-in code for an operator over SSH.
  # It runs as the service user with the service environment, including the
  # runtime environment file, so the printed code verifies through the normal
  # HTTP endpoint. The code never travels over HTTP.
  loginCode = pkgs.writeShellScriptBin "refl-login-code" ''
    exec ${config.systemd.package}/bin/systemd-run \
      --pipe --wait --quiet --collect \
      --uid=refl --gid=refl \
      ${
        optionalString (
          cfg.environmentFile != null
        ) "--property=EnvironmentFile=${lib.escapeShellArg cfg.environmentFile}"
      } \
      ${
        lib.concatStringsSep " " (
          lib.mapAttrsToList (
            name: value: "--setenv=${lib.escapeShellArg "${name}=${value}"}"
          ) serverEnvironment
        )
      } \
      ${cfg.package}/bin/refl-server login-code "$@"
  '';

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

  # pgBackRest runs as the postgres user and must read the data directory and
  # write only the repository, its log and its lock directory.
  pgbackrestSandbox = {
    User = "postgres";
    Group = "postgres";
    EnvironmentFile = optional (cfg.backup.environmentFile != null) cfg.backup.environmentFile;
    ProtectSystem = "strict";
    ProtectHome = true;
    PrivateTmp = true;
    PrivateDevices = true;
    NoNewPrivileges = true;
    CapabilityBoundingSet = "";
    AmbientCapabilities = [ ];
    ReadWritePaths = [
      cfg.backup.repoPath
      "/var/log/pgbackrest"
      "/run/pgbackrest"
    ];
    RestrictAddressFamilies = [
      "AF_UNIX"
      "AF_INET"
      "AF_INET6"
    ];
    UMask = "0077";
  };

  pgbackrest = "${pkgs.pgbackrest}/bin/pgbackrest --config=/etc/pgbackrest.conf --stanza=refl";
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

    dictionaryAudio = mkOption {
      type = types.nullOr types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.dictionary-audio;
      defaultText = lib.literalExpression "self.packages.\${system}.dictionary-audio";
      description = ''
        Recordings of the reference dictionary (docs/05, «Озвучка»), about a
        gigabyte. Without them the client has the words of the catalogue only,
        and a tap on another word's button says that there is no sound.
      '';
    };

    magazine = {
      enable = mkEnableOption "the daily magazine (docs/16, «Журнал»): a copy of the branch `magazine`, refreshed every hour";

      repository = mkOption {
        type = types.str;
        default = "https://github.com/shkrjnv/refl.git";
        description = "The repository whose branch `magazine` holds the issues.";
      };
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

    logFormat = mkOption {
      type = types.enum [
        "text"
        "json"
      ];
      default = "text";
      description = "Server log format. JSON is for the pilot's log pipeline.";
    };

    smtp.from = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "refl@example.com";
      description = ''
        Sender address (`SMTP_FROM`). `SMTP_URL`, which carries the credentials,
        comes from `environmentFile`; without `SMTP_URL`, sign-in codes go to
        stderr in dev mode and nowhere otherwise.
      '';
    };

    metricsAddr = mkOption {
      type = types.str;
      default = "127.0.0.1:9464";
      description = "Address of the Prometheus /metrics listener, separate from nginx.";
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

    backup = {
      enable = mkEnableOption "pgBackRest backups";

      repoPath = mkOption {
        type = types.str;
        default = "/var/lib/pgbackrest";
        description = "Local pgBackRest repository path (created for the postgres user).";
      };

      retentionFull = mkOption {
        type = types.ints.positive;
        default = 2;
        description = "Number of full backups kept in each repository.";
      };

      retentionDiff = mkOption {
        type = types.ints.positive;
        default = 6;
        description = "Number of differential backups kept in each repository.";
      };

      environmentFile = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "/run/secrets/pgbackrest.env";
        description = ''
          Runtime EnvironmentFile with S3 credentials
          (`PGBACKREST_REPO2_S3_KEY`, `PGBACKREST_REPO2_S3_KEY_SECRET`,
          optionally `PGBACKREST_REPO2_S3_TOKEN`) and the encryption
          passphrase `PGBACKREST_REPO2_CIPHER_PASS`: repo2 leaves the server,
          so it is always encrypted. It is never copied into the Nix store.
        '';
      };

      s3 = {
        enable = mkEnableOption "an S3-compatible second repository";

        bucket = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "refl-backups";
          description = "S3 bucket name (repo2).";
        };

        endpoint = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "s3.example.com";
          description = "S3-compatible endpoint host (repo2).";
        };

        region = mkOption {
          type = types.str;
          default = "us-east-1";
          description = "S3 region (repo2).";
        };

        path = mkOption {
          type = types.str;
          default = "/refl";
          description = "Path inside the bucket for the repository (repo2-path).";
        };

        port = mkOption {
          type = types.port;
          default = 443;
          description = "S3 storage port (repo2-storage-port): 443 for AWS, 9000 for MinIO.";
        };

        caFile = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "/etc/ssl/certs/minio-ca.crt";
          description = ''
            CA certificate file for repo2 TLS (repo2-storage-ca-file). Null uses
            the system trust store. TLS verification is always on.
          '';
        };

        uriStyle = mkOption {
          type = types.enum [
            "path"
            "host"
          ];
          default = "path";
          description = "S3 URI style: path for MinIO and most S3-compatible stores, host for AWS.";
        };
      };
    };

    monitoring = {
      enable = mkEnableOption "Prometheus, Grafana and the node/PostgreSQL exporters";

      grafanaPort = mkOption {
        type = types.port;
        default = 3001;
        description = "Grafana HTTP port on 127.0.0.1; 3001 avoids the server's default :3000.";
      };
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
      {
        assertion = !cfg.backup.enable || cfg.database.createLocally;
        message = ''
          services.refl.backup.enable needs a local PostgreSQL
          (services.refl.database.createLocally = true): pgBackRest has to know
          the data directory.
        '';
      }
      {
        assertion =
          !cfg.backup.s3.enable || (cfg.backup.s3.bucket != null && cfg.backup.s3.endpoint != null);
        message = ''
          services.refl.backup.s3 needs both bucket and endpoint.
        '';
      }
      {
        assertion = !cfg.backup.s3.enable || cfg.backup.environmentFile != null;
        message = ''
          services.refl.backup.s3 needs services.refl.backup.environmentFile
          with the S3 keys and PGBACKREST_REPO2_CIPHER_PASS (repo2 is encrypted).
        '';
      }
      {
        assertion = !cfg.monitoring.enable || cfg.database.createLocally;
        message = ''
          services.refl.monitoring uses the local PostgreSQL exporter and needs
          services.refl.database.createLocally = true.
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
      settings = mkIf cfg.backup.enable {
        archive_mode = "on";
        # Five minutes is the RPO from docs/13: a quiet cluster still switches
        # and archives a WAL segment at least this often.
        archive_timeout = 300;
        archive_command = "${pkgs.pgbackrest}/bin/pgbackrest --config=/etc/pgbackrest.conf --stanza=refl archive-push %p";
      };
    };

    # The archive command runs inside the PostgreSQL unit, which has
    # ProtectSystem=strict; grant it the repository, log and lock directories.
    systemd.services.postgresql.serviceConfig.ReadWritePaths = mkIf cfg.backup.enable [
      cfg.backup.repoPath
      "/var/log/pgbackrest"
      "/run/pgbackrest"
    ];

    # archive_command runs inside the PostgreSQL unit, so it needs the S3
    # credentials too when the second repository is configured.
    systemd.services.postgresql.serviceConfig.EnvironmentFile = mkIf (
      cfg.backup.enable && cfg.backup.s3.enable && cfg.backup.environmentFile != null
    ) [ cfg.backup.environmentFile ];

    # pgBackRest writes `restore_command = 'pgbackrest ... archive-get'` into
    # postgresql.auto.conf during a restore. The PostgreSQL unit's PATH must
    # contain the binary for a restored cluster to start.
    systemd.services.postgresql.path = mkIf cfg.backup.enable [ pkgs.pgbackrest ];

    systemd.tmpfiles.rules = mkIf cfg.backup.enable [
      "d ${cfg.backup.repoPath} 0700 postgres postgres - -"
      "d /var/log/pgbackrest 0750 postgres postgres - -"
      "d /run/pgbackrest 0750 postgres postgres - -"
    ];

    environment.etc."pgbackrest.conf" = mkIf cfg.backup.enable {
      mode = "0444";
      text = ''
        [global]
        repo1-path = ${cfg.backup.repoPath}
        repo1-retention-full = ${toString cfg.backup.retentionFull}
        repo1-retention-diff = ${toString cfg.backup.retentionDiff}
        lock-path = /run/pgbackrest
        log-path = /var/log/pgbackrest
        start-fast = y
        ${optionalString cfg.backup.s3.enable ''
          repo2-type = s3
          repo2-path = ${cfg.backup.s3.path}
          repo2-cipher-type = aes-256-cbc
          repo2-retention-full = ${toString cfg.backup.retentionFull}
          repo2-retention-diff = ${toString cfg.backup.retentionDiff}
          repo2-s3-bucket = ${cfg.backup.s3.bucket}
          repo2-s3-endpoint = ${cfg.backup.s3.endpoint}
          repo2-s3-region = ${cfg.backup.s3.region}
          repo2-s3-uri-style = ${cfg.backup.s3.uriStyle}
          repo2-storage-verify-tls = y
          repo2-storage-port = ${toString cfg.backup.s3.port}
          ${optionalString (cfg.backup.s3.caFile != null) ''
            repo2-storage-ca-file = ${cfg.backup.s3.caFile}
          ''}
        ''}

        [refl]
        pg1-path = ${config.services.postgresql.dataDir}
        pg1-port = ${toString config.services.postgresql.settings.port}
        pg1-socket-path = /run/postgresql
        pg1-user = postgres
      '';
    };

    systemd.services.pgbackrest-stanza-create = mkIf cfg.backup.enable {
      description = "Create the pgBackRest stanza for refl";
      wantedBy = [ "multi-user.target" ];
      after = [ "postgresql.service" ];
      requires = [ "postgresql.service" ];
      serviceConfig = pgbackrestSandbox // {
        Type = "oneshot";
        ExecStart = "${pgbackrest} stanza-create";
      };
    };

    systemd.services.pgbackrest-full = mkIf cfg.backup.enable {
      description = "pgBackRest full backup of refl";
      after = [
        "postgresql.service"
        "pgbackrest-stanza-create.service"
      ];
      requires = [
        "postgresql.service"
        "pgbackrest-stanza-create.service"
      ];
      serviceConfig = pgbackrestSandbox // {
        Type = "oneshot";
        ExecStart = [
          "${pgbackrest} --repo=1 --type=full backup"
        ]
        ++ optional cfg.backup.s3.enable "${pgbackrest} --repo=2 --type=full backup";
      };
    };

    # auto: a differential once a full exists, a full otherwise. A fresh
    # deployment must not fail its first daily backup because the weekly
    # full has not run yet.
    systemd.services.pgbackrest-diff = mkIf cfg.backup.enable {
      description = "pgBackRest differential backup of refl";
      after = [
        "postgresql.service"
        "pgbackrest-stanza-create.service"
        "pgbackrest-full.service"
      ];
      requires = [
        "postgresql.service"
        "pgbackrest-stanza-create.service"
      ];
      serviceConfig = pgbackrestSandbox // {
        Type = "oneshot";
        ExecStart = [
          "${pgbackrest} --repo=1 --type=auto backup"
        ]
        ++ optional cfg.backup.s3.enable "${pgbackrest} --repo=2 --type=auto backup";
      };
    };

    systemd.timers.pgbackrest-full = mkIf cfg.backup.enable {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "Sun *-*-* 02:00:00";
        Persistent = true;
        RandomizedDelaySec = "30m";
      };
    };
    systemd.timers.pgbackrest-diff = mkIf cfg.backup.enable {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "*-*-* 04:00:00";
        Persistent = true;
        RandomizedDelaySec = "30m";
      };
    };

    services.nginx = mkIf cfg.nginx.enable {
      enable = true;
      recommendedProxySettings = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      # Per-IP limit for the three sign-in endpoints (docs/13, «Ограничения
      # входа по коду»). The rest of /v1/ stays unlimited: throttling sync,
      # refresh or logout would hit learners who are already signed in.
      appendHttpConfig = ''
        limit_req_zone $binary_remote_addr zone=refl_auth:10m rate=10r/m;
        limit_req_status 429;
      '';
      virtualHosts.${cfg.domain} = {
        root = cfg.webPackage;
        enableACME = cfg.nginx.enableACME;
        forceSSL = cfg.nginx.forceSSL;
        locations = {
          "= /v1/auth/request-code" = signInLocation;
          "= /v1/auth/verify-code" = signInLocation;
          "= /v1/auth/telegram" = signInLocation;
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
          # The reference dictionary: a missing file means «no such word»,
          # not a page of the app.
          "/reference/" = {
            extraConfig = ''
              add_header Cache-Control "public, max-age=604800";
              try_files $uri =404;
            '';
          };
          # Recordings of words: a file changes with its word only.
          "/audio/" = {
            extraConfig = ''
              add_header Cache-Control "public, max-age=604800";
              try_files $uri =404;
            '';
          };
          # Issues made every day by GitHub Actions. Their names carry the
          # version; the list changes with every issue.
          "/magazine/" = {
            extraConfig = ''
              ${optionalString cfg.magazine.enable "root /var/lib/refl-magazine;"}
              add_header Cache-Control "public, max-age=604800";
              try_files $uri =404;
            '';
          };
          "= /magazine/index.json" = {
            extraConfig = ''
              ${optionalString cfg.magazine.enable "root /var/lib/refl-magazine;"}
              add_header Cache-Control "no-cache";
              try_files $uri =404;
            '';
          };
          "/audio/dictionary/" = mkIf (cfg.dictionaryAudio != null) {
            alias = "${cfg.dictionaryAudio}/";
            extraConfig = ''
              add_header Cache-Control "public, max-age=604800";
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

    services.prometheus = mkIf cfg.monitoring.enable {
      enable = true;
      listenAddress = "127.0.0.1";
      port = 9090;
      scrapeConfigs = [
        {
          job_name = "refl";
          static_configs = [
            {
              targets = [ cfg.metricsAddr ];
            }
          ];
        }
        {
          job_name = "node";
          static_configs = [
            {
              targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.node.port}" ];
            }
          ];
        }
        {
          job_name = "postgres";
          static_configs = [
            {
              targets = [
                "127.0.0.1:${toString config.services.prometheus.exporters.postgres.port}"
              ];
            }
          ];
        }
      ];
      exporters.node.enable = true;
      exporters.postgres = {
        enable = true;
        runAsLocalSuperUser = true;
      };
    };

    services.grafana = mkIf cfg.monitoring.enable {
      enable = true;
      settings.server = {
        http_addr = "127.0.0.1";
        http_port = cfg.monitoring.grafanaPort;
        domain = "localhost";
      };
      # nixos-26.11 requires an explicit secret_key. Keep it out of the Nix
      # store: generate it on first start and read it through Grafana's file
      # provider.
      settings.security.secret_key = "$__file{/var/lib/grafana/secret_key}";
      provision = {
        enable = true;
        datasources.settings.datasources = [
          {
            name = "Prometheus";
            uid = "prometheus";
            type = "prometheus";
            access = "proxy";
            url = "http://127.0.0.1:9090";
            isDefault = true;
          }
        ];
        dashboards.settings.providers = [
          {
            name = "refl";
            type = "file";
            options.path = ./grafana;
          }
        ];
      };
    };

    systemd.services.grafana.preStart = mkIf cfg.monitoring.enable ''
      key=/var/lib/grafana/secret_key
      if [ ! -s "$key" ]; then
        printf '%s' "$(${pkgs.openssl}/bin/openssl rand -hex 32)" > "$key"
        ${pkgs.coreutils}/bin/chmod 0400 "$key"
      fi
    '';

    networking.firewall.allowedTCPPorts = mkIf (cfg.nginx.enable && cfg.openFirewall) [
      80
      443
    ];

    environment.systemPackages = [ loginCode ];

    # A new copy is made aside and put in place by a rename, so a reader never
    # meets half of it. Without the network the old copy stays.
    systemd.services.refl-magazine = mkIf cfg.magazine.enable {
      description = "Refresh the refl magazine";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      path = [
        pkgs.git
        pkgs.coreutils
      ];
      script = ''
        rm -rf next
        git clone --quiet --depth 1 --branch magazine ${lib.escapeShellArg cfg.magazine.repository} next
        test -s next/index.json
        rm -rf next/.git old
        if [ -e magazine ]; then mv magazine old; fi
        mv next magazine
        rm -rf old
      '';
      serviceConfig = {
        Type = "oneshot";
        # nginx reads the folder, so it cannot belong to a dynamic user.
        User = "refl";
        Group = "refl";
        ProtectSystem = "strict";
        PrivateTmp = true;
        StateDirectory = "refl-magazine";
        StateDirectoryMode = "0755";
        WorkingDirectory = "/var/lib/refl-magazine";
        UMask = "0022";
        ProtectHome = true;
        PrivateDevices = true;
        NoNewPrivileges = true;
        CapabilityBoundingSet = "";
      };
    };
    systemd.timers.refl-magazine = mkIf cfg.magazine.enable {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = "1h";
      };
    };

    systemd.services.refl-server = {
      description = "refl server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ] ++ optional cfg.database.createLocally "postgresql.service";
      requires = optional cfg.database.createLocally "postgresql.service";
      environment = serverEnvironment;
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
