# I5 acceptance: the S3 backup path is real. MinIO runs in the VM with a
# self-signed certificate generated at build time; pgBackRest pushes an
# encrypted full backup to repo2, the objects do not contain the plain text of
# the inserted row, and the database is restored from repo2 alone.
{
  pkgs,
  self,
  content,
  # nixos-unstable 26.11 dropped the MinIO package and its NixOS module, so
  # the flake pins nixos-26.05 for these two binaries only. The test starts
  # MinIO with a small service below instead of `services.minio`.
  minioPkgs,
}:
let
  testBundle = import ./test-bundle.nix { inherit pkgs content; };
  bench = testBundle.bench;

  minioUser = "refl-minio";
  minioPassword = "refl-minio-secret";
  cipherPass = "refl-cipher-passphrase";
  bucket = "refl-backups";

  # A self-signed certificate used both as the MinIO server certificate and as
  # the CA the clients trust. Test-only: the key never leaves the VM/store.
  minioTls = pkgs.runCommand "refl-minio-tls" { nativeBuildInputs = [ pkgs.openssl ]; } ''
    mkdir -p $out
    ${pkgs.openssl}/bin/openssl req -x509 -newkey rsa:2048 -sha256 -nodes -days 3650 \
      -keyout $out/private.key -out $out/public.crt \
      -subj "/CN=127.0.0.1" \
      -addext "subjectAltName=IP:127.0.0.1,DNS:localhost" \
      -addext "basicConstraints=critical,CA:TRUE" \
      -addext "keyUsage=critical,digitalSignature,keyEncipherment,keyCertSign"
  '';

in
pkgs.testers.nixosTest {
  name = "refl-s3";

  nodes.machine =
    { ... }:
    {
      imports = [ self.nixosModules.refl ];

      virtualisation.memorySize = 3072;
      virtualisation.diskSize = 4096;

      environment.systemPackages = [
        pkgs.curl
        pkgs.pgbackrest
        minioPkgs.minio-client
      ];

      # Trust the self-signed MinIO certificate system-wide too: mc uses the
      # system pool, and pgBackRest is given the same file explicitly below.
      security.pki.certificateFiles = [ (minioTls + "/public.crt") ];

      # nixos-26.11 removed services.minio; run the pinned binary with the
      # same TLS/data layout the old module used.
      users.users.minio = {
        isSystemUser = true;
        group = "minio";
      };
      users.groups.minio = { };

      systemd.services.minio = {
        description = "MinIO S3 server (test only)";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        environment = {
          MINIO_ROOT_USER = minioUser;
          MINIO_ROOT_PASSWORD = minioPassword;
          MINIO_REGION = "us-east-1";
          MINIO_BROWSER = "off";
        };
        serviceConfig = {
          User = "minio";
          Group = "minio";
          ExecStart = "${minioPkgs.minio}/bin/minio server --address 127.0.0.1:9000 --console-address 127.0.0.1:9001 --config-dir /var/lib/minio/config --certs-dir /var/lib/minio/certs /var/lib/minio/data";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/minio/data 0700 minio minio - -"
        "d /var/lib/minio/config 0700 minio minio - -"
        "d /var/lib/minio/certs 0700 minio minio - -"
        "C+ /var/lib/minio/certs/private.key 0400 minio minio - ${minioTls}/private.key"
        "C+ /var/lib/minio/certs/public.crt 0644 minio minio - ${minioTls}/public.crt"
      ];

      # The S3 key/secret and the repo2 cipher passphrase. Test-only values;
      # the real file is a runtime secret outside the Nix store. The file is
      # owned by postgres so the restore commands in the test can source it.
      environment.etc."refl-backup.env" = {
        mode = "0400";
        user = "postgres";
        group = "postgres";
        text = ''
          PGBACKREST_REPO2_S3_KEY=${minioUser}
          PGBACKREST_REPO2_S3_KEY_SECRET=${minioPassword}
          PGBACKREST_REPO2_CIPHER_PASS=${cipherPass}
          SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt
        '';
      };

      # pgBackRest's stanza-create runs at boot; the bucket must exist first.
      # mc trusts the system CA (security.pki above) through SSL_CERT_FILE.
      systemd.services.refl-minio-bucket = {
        description = "Create the refl pgBackRest bucket in MinIO";
        wantedBy = [ "multi-user.target" ];
        after = [ "minio.service" ];
        requires = [ "minio.service" ];
        before = [ "pgbackrest-stanza-create.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          Environment = [
            "MC_CONFIG_DIR=/run/refl-mc"
            # mc falls back to getent when HOME is unset, and getent is not in
            # the unit's PATH; a HOME makes it use that directory directly.
            "HOME=/run/refl-mc"
            "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
          ];
          ExecStart = pkgs.writeShellScript "refl-minio-bucket" ''
            set -u
            ${pkgs.coreutils}/bin/mkdir -p /run/refl-mc
            alias_out=""
            mb_out=""
            for ((attempt = 1; attempt <= 60; attempt++)); do
              if alias_out=$(${minioPkgs.minio-client}/bin/mc alias set local https://127.0.0.1:9000 \
                   ${minioUser} ${minioPassword} 2>&1) \
                 && mb_out=$(${minioPkgs.minio-client}/bin/mc mb --ignore-existing local/${bucket} 2>&1); then
                exit 0
              fi
              ${pkgs.coreutils}/bin/sleep 1
            done
            printf 'bucket creation failed after 60 attempts\nalias: %s\nmb: %s\n' "$alias_out" "$mb_out" >&2
            ${pkgs.coreutils}/bin/ls -l /etc/ssl/certs/ca-bundle.crt >&2 || true
            exit 1
          '';
        };
      };

      services.refl = {
        dictionaryAudio = null;
        enable = true;
        domain = "localhost";
        bindAddr = "127.0.0.1:3000";
        registrationMode = "closed";
        bundle = testBundle.bundle + "/bundle.json";
        nginx.enableACME = false;
        nginx.forceSSL = false;
        backup = {
          enable = true;
          repoPath = "/var/lib/pgbackrest";
          environmentFile = "/etc/refl-backup.env";
          s3 = {
            enable = true;
            bucket = bucket;
            endpoint = "127.0.0.1";
            port = 9000;
            region = "us-east-1";
            path = "/refl";
            caFile = toString (minioTls + "/public.crt");
          };
        };
      };
    };

  testScript = ''
    machine.start()
    machine.wait_for_unit("postgresql.service")
    machine.wait_for_unit("refl-server.service", timeout=300)

    # One user and one event through SQL: the test is about the S3 backup.
    machine.succeed(
        """sudo -u postgres psql -d refl -v ON_ERROR_STOP=1 <<'SQL'
    INSERT INTO users (id, public_code, display_name, interface_lang)
    VALUES ('01930000-0000-4000-8000-000000000001', 'ABCDEFGH', 'backup-test', 'en');
    INSERT INTO events (event_id, learner_id, session_id, schema_version, client_ts, server_ts, event_type, payload)
    VALUES ('01930000-0000-7000-8000-000000000001', '01930000-0000-4000-8000-000000000001', NULL, 1, 0, 0, 'lesson_started', '{"type":"lesson_started","lesson":"lesson.articles"}'::jsonb);
    SQL"""
    )
    machine.succeed(
        "sudo -u postgres psql -d refl -Atc \"SELECT count(*) FROM events WHERE learner_id = '01930000-0000-4000-8000-000000000001'\" | grep -qx 1"
    )

    # The module's full unit backs up to repo1 and repo2.
    machine.succeed("systemctl start pgbackrest-full.service")
    machine.succeed(
        "sudo -u postgres bash -c 'set -a; . /etc/refl-backup.env; exec pgbackrest --config=/etc/pgbackrest.conf --stanza=refl --repo=2 info' | grep -q 'full backup'"
    )
    machine.succeed(
        "sudo -u postgres bash -c 'set -a; . /etc/refl-backup.env; exec pgbackrest --config=/etc/pgbackrest.conf --stanza=refl --repo=2 info' | grep -q 'cipher: aes-256-cbc'"
    )

    # Repo2 leaves the server encrypted: the row's plain text must not appear
    # in the MinIO data directory.
    machine.fail("grep -R -a 'backup-test' /var/lib/minio/data")

    machine.succeed("systemctl stop refl-server.service")
    machine.succeed(
        "sudo -u postgres psql -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE refl WITH (FORCE)'"
    )
    machine.fail("sudo -u postgres psql -d refl -c 'SELECT 1'")

    machine.succeed("systemctl stop postgresql.service")
    # Restore the backup that lives in repo2 (S3), not the local repo1.
    # --type=immediate stops at the backup's consistency point;
    # --target-action=promote leaves recovery so the cluster accepts writes.
    machine.succeed(
        "sudo -u postgres bash -c 'set -a; . /etc/refl-backup.env; exec pgbackrest --config=/etc/pgbackrest.conf --stanza=refl --repo=2 --delta --type=immediate --target-action=promote restore'"
    )
    machine.succeed("systemctl start postgresql.service")
    machine.wait_for_unit("postgresql.service")
    machine.wait_until_succeeds("sudo -u postgres psql -d refl -Atc 'SELECT 1'", timeout=120)

    machine.succeed(
        "sudo -u postgres psql -d refl -Atc \"SELECT count(*) FROM events WHERE learner_id = '01930000-0000-4000-8000-000000000001'\" | grep -qx 1"
    )
    machine.succeed(
        "sudo -u postgres psql -d refl -Atc \"SELECT display_name FROM users WHERE id = '01930000-0000-4000-8000-000000000001'\" | grep -qx backup-test"
    )

    machine.succeed("systemctl start refl-server.service")
    machine.wait_for_unit("refl-server.service")
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1/v1/content/active | grep -q '${bench.content_version}'",
        timeout=60,
    )
  '';
}
