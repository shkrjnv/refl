# A VM test of the whole deployment: local PostgreSQL, the imported content
# bundle, refl-server behind nginx, and the static web client.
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
  name = "refl";

  nodes.machine =
    { ... }:
    {
      imports = [ self.nixosModules.refl ];

      virtualisation.memorySize = 2048;
      virtualisation.diskSize = 2048;

      environment.systemPackages = [ pkgs.curl ];

      services.refl = {
        enable = true;
        domain = "localhost";
        bindAddr = "127.0.0.1:3000";
        registrationMode = "closed";
        bundle = testBundle.bundle + "/bundle.json";
        # Created below with the bootstrap admin; the operator command reads
        # the same environment as the server.
        environmentFile = "/var/lib/refl-secrets/refl.env";
        # One file in place of the archive.
        dictionaryAudio = pkgs.runCommand "dictionary-audio-test" { } ''
          mkdir -p $out/ab
          echo sound > $out/ab/abacus.mp3
        '';
        nginx.enableACME = false;
        nginx.forceSSL = false;
      };
    };

  testScript = ''
    machine.start()
    # The server needs the runtime environment file; ADMIN_EMAIL makes the
    # first operator-issued code sign in as the bootstrap admin.
    machine.succeed("install -d -m 0700 /var/lib/refl-secrets")
    machine.succeed("echo ADMIN_EMAIL=admin@example.com > /var/lib/refl-secrets/refl.env")
    machine.succeed("chmod 0400 /var/lib/refl-secrets/refl.env")
    machine.succeed("systemctl restart refl-server.service")
    machine.wait_for_unit("postgresql.service")
    machine.wait_for_unit("refl-server.service", timeout=300)
    machine.wait_for_open_port(80)

    # /health is proxied to refl-server, not served from the web root.
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1/health | grep -q '\"status\":\"ok\"'",
        timeout=60,
    )
    # The SPA shell comes from webPackage.
    machine.succeed(
        "curl -fsS http://127.0.0.1/ | grep -q '<div id=\"root\"></div>'"
    )
    machine.succeed("curl -fsS http://127.0.0.1/audio/dictionary/ab/abacus.mp3 | grep -q sound")
    # A missing recording is not a page of the app.
    machine.fail("curl -fsS http://127.0.0.1/audio/dictionary/ab/none.mp3")
    # import-bundle ran in ExecStartPre and activated the bench content.
    machine.succeed(
        "curl -fsS http://127.0.0.1/v1/content/active | grep -q '${bench.content_version}'"
    )

    # The metrics listener is separate from nginx and uses route templates.
    machine.succeed(
        "curl -fsS http://127.0.0.1:9464/metrics | grep -q 'refl_http_requests_total'"
    )
    machine.succeed(
        "curl -fsS http://127.0.0.1:9464/metrics | grep -q 'refl_http_request_duration_seconds'"
    )
    machine.succeed(
        "curl -fsS http://127.0.0.1:9464/metrics | grep -q 'refl_build_info'"
    )
    machine.succeed(
        "curl -fsS http://127.0.0.1:9464/metrics | grep -q 'route=\"/health\"'"
    )
    # The periodic activity task runs once at startup and sets its gauges even
    # on an empty database, so the pilot dashboard has data from day one.
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1:9464/metrics | grep -q 'refl_learners_regular'",
        timeout=60,
    )

    # The operator command prints a code and its expiry to stdout; the code
    # signs in through the normal HTTP endpoint as the bootstrap admin.
    code = machine.succeed(
        "refl-login-code admin@example.com | sed -n 's/^code: //p'"
    ).strip()
    assert len(code) == 6, code
    machine.succeed(
        "curl -fsS -X POST http://127.0.0.1/v1/auth/verify-code "
        "-H 'content-type: application/json' "
        f"-d '{{\"email\":\"admin@example.com\",\"code\":\"{code}\"}}' "
        "| grep -q '\"access_token\"'"
    )

    # nginx limits sign-in per IP to 10 requests a minute with a burst of 5
    # (docs/13, «Ограничения входа по коду»): 16 rapid requests, each for a
    # fresh address so no server-side limit fires, must produce at least one
    # 429.
    statuses = [
        machine.succeed(
            "curl -s -o /dev/null -w '%{http_code}' -X POST "
            "http://127.0.0.1/v1/auth/request-code "
            "-H 'content-type: application/json' "
            f"-d '{{\"email\":\"burst{i}@example.com\"}}'"
        ).strip()
        for i in range(16)
    ]
    assert "429" in statuses, statuses

    # The same burst on /v1/auth/refresh, from the IP that has just used up its
    # sign-in budget, reaches the server every time: 401 for a made-up token.
    statuses = [
        machine.succeed(
            "curl -s -o /dev/null -w '%{http_code}' -X POST "
            "http://127.0.0.1/v1/auth/refresh "
            "-H 'content-type: application/json' "
            "-d '{\"refresh_token\":\"made-up\"}'"
        ).strip()
        for _ in range(16)
    ]
    assert statuses == ["401"] * 16, statuses
  '';
}
