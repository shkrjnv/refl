# I4 acceptance: the sign-in code is delivered through SMTP and arrives in a
# local mailpit instance. The response code (DEV_AUTH=1) must appear in the
# message body.
{
  pkgs,
  self,
  content,
}:
let
  testBundle = import ./test-bundle.nix { inherit pkgs content; };
in
pkgs.testers.nixosTest {
  name = "refl-mail";

  nodes.machine =
    { ... }:
    {
      imports = [ self.nixosModules.refl ];

      virtualisation.memorySize = 2048;
      virtualisation.diskSize = 2048;

      environment.systemPackages = [
        pkgs.curl
        pkgs.jq
      ];

      services.mailpit.instances.refl = { };

      environment.etc."refl-mail.env".text = ''
        SMTP_URL=smtp://127.0.0.1:1025
        DEV_AUTH=1
      '';

      services.refl = {
        dictionaryAudio = null;
        enable = true;
        domain = "localhost";
        bindAddr = "127.0.0.1:3000";
        registrationMode = "closed";
        bundle = testBundle.bundle + "/bundle.json";
        nginx.enableACME = false;
        nginx.forceSSL = false;
        environmentFile = "/etc/refl-mail.env";
        smtp.from = "refl@example.test";
      };
    };

  testScript = ''
    import json

    machine.start()
    machine.wait_for_unit("mailpit-refl.service")
    machine.wait_for_unit("refl-server.service", timeout=300)
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1/health | grep -q '\"status\":\"ok\"'",
        timeout=60,
    )

    response = machine.succeed(
        "curl -fsS -X POST http://127.0.0.1/v1/auth/request-code "
        "-H 'content-type: application/json' "
        "-d '{\"email\":\"learner@example.test\",\"lang\":\"ru\"}'"
    )
    code = json.loads(response)["code"]
    assert len(code) == 6

    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1:8025/api/v1/messages | jq -e '.messages | length > 0'",
        timeout=60,
    )
    message_id = machine.succeed(
        "curl -fsS http://127.0.0.1:8025/api/v1/messages | jq -r '.messages[0].ID'"
    ).strip()
    subject = machine.succeed(
        f"curl -fsS http://127.0.0.1:8025/api/v1/message/{message_id} | jq -r '.Subject'"
    )
    body = machine.succeed(
        f"curl -fsS http://127.0.0.1:8025/api/v1/message/{message_id} | jq -r '.Text'"
    )
    assert "refl" in subject, subject
    assert code in body, body
    assert "10" in body
  '';
}
