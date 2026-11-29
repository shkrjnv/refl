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
        nginx.enableACME = false;
        nginx.forceSSL = false;
      };
    };

  testScript = ''
    machine.start()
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
  '';
}
