# I2 acceptance: take a full pgBackRest backup, drop the database, restore,
# and read the rows back. A backup that is never restored in a test does not
# count.
{
  pkgs,
  self,
  content,
}:
let
  testBundle = import ./test-bundle.nix { inherit pkgs content; };
  bench = testBundle.bench;
in
pkgs.testers.nixosTest {
  name = "refl-restore";

  nodes.machine =
    { ... }:
    {
      imports = [ self.nixosModules.refl ];

      virtualisation.memorySize = 2048;
      virtualisation.diskSize = 4096;

      environment.systemPackages = [
        pkgs.curl
        pkgs.pgbackrest
      ];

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
        };
      };
    };

  testScript = ''
    machine.start()
    machine.wait_for_unit("postgresql.service")
    machine.wait_for_unit("refl-server.service", timeout=300)

    # One user and one event through SQL: the test is about pgBackRest, not
    # about the sync endpoint.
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

    machine.succeed("systemctl start pgbackrest-full.service")
    machine.succeed(
        "sudo -u postgres pgbackrest --config=/etc/pgbackrest.conf --stanza=refl info | grep -q 'full backup'"
    )

    machine.succeed("systemctl stop refl-server.service")
    machine.succeed(
        "sudo -u postgres psql -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE refl WITH (FORCE)'"
    )
    machine.fail("sudo -u postgres psql -d refl -c 'SELECT 1'")

    machine.succeed("systemctl stop postgresql.service")
    # --type=immediate stops at the backup's consistency point. The default
    # would replay the WAL archived after the drop and drop the database again.
    # Without --target-action=promote PostgreSQL stays in recovery (read-only).
    machine.succeed(
        "sudo -u postgres pgbackrest --config=/etc/pgbackrest.conf --stanza=refl --repo=1 --delta --type=immediate --target-action=promote restore"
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

    # The imported content was in the backup too: the server starts and serves
    # the bench bundle after the restore.
    machine.succeed("systemctl start refl-server.service")
    machine.wait_for_unit("refl-server.service")
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1/v1/content/active | grep -q '${bench.content_version}'",
        timeout=60,
    )
  '';
}
