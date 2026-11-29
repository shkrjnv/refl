# A VM test of the whole deployment: local PostgreSQL, the imported content
# bundle, refl-server behind nginx, and the static web client.
{
  pkgs,
  self,
  content,
}:
let
  lib = pkgs.lib;
  benchBundle = ../../content/bench/v3/bundle.json;
  bench = lib.importJSON benchBundle;
  lexiconVersion = bench.content.lexicon.version;

  # The bench bundles are stored without their SCOWL lexicon. The real content
  # build produces the same lexicon version (both use the flake-locked SCOWL),
  # so pair the small bench bundle with that file.
  testBundle = pkgs.runCommand "refl-test-bundle" { } ''
    mkdir -p $out
    cp ${benchBundle} $out/bundle.json
    cp ${content}/lexicon-${lexiconVersion}.txt $out/lexicon-${lexiconVersion}.txt
  '';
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
        bundle = testBundle + "/bundle.json";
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
  '';
}
