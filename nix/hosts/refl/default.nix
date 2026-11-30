# The pilot host: one KVM VPS at Eskiz (2 vCPU, 4 GB RAM, 40 GB disk).
# The disk layout and the boot loader are in disko.nix, the QEMU guest profile
# and virtio drivers in hardware.nix. nix/HOST.md is the install runbook.
{ mkReflWeb, ... }:
let
  # Public Telegram bot identity baked into the web bundle. The bot token is
  # secret and stays in /var/lib/refl-secrets/refl.env; these two values are
  # shown to every visitor by the login widget. Empty values keep the Telegram
  # button off.
  # TODO(I8): fill both from @BotFather when the bot id and username are known.
  telegramBotId = "";
  telegramBotUsername = "";
in
{
  imports = [
    ./hardware.nix
    ./disko.nix
  ];

  networking.hostName = "refl";

  # The provider assigns a static address; there is no DHCP on this network.
  # The interface name differs between installs, so match every en* interface.
  networking.useDHCP = false;
  networking.useNetworkd = true;
  systemd.network.networks."10-wan" = {
    matchConfig.Name = "en*";
    address = [ "170.168.6.221/24" ];
    routes = [
      {
        Destination = "0.0.0.0/0";
        Gateway = "170.168.6.1";
      }
    ];
  };
  networking.nameservers = [
    "1.1.1.1"
    "8.8.8.8"
  ];

  # Only SSH, HTTP and HTTPS face the internet. Prometheus, Grafana and the
  # server's /metrics listener stay on 127.0.0.1; reach Grafana through an SSH
  # tunnel (nix/HOST.md).
  networking.firewall.allowedTCPPorts = [
    22
    80
    443
  ];

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };
  # This public key is the only way in. Never add a password here.
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA8wQSvI3z0jUCazoQL6tFCjEJVROCgFKSsUKw5fp4gp shfayz0777@gmail.com"
  ];

  services.refl = {
    enable = true;
    domain = "refl.uz";
    registrationMode = "closed";
    database.createLocally = true;
    backup.enable = true;
    monitoring.enable = true;
    # Telegram sign-in needs the public bot identity at web build time.
    webPackage = mkReflWeb {
      inherit telegramBotId telegramBotUsername;
    };
    # Runtime secrets, created by hand after the install (nix/HOST.md).
    environmentFile = "/var/lib/refl-secrets/refl.env";
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "shfayz0777@gmail.com";
  };

  # The disk is 40 GB. Keep the Nix store, the journal and Prometheus from
  # growing without bound.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  boot.loader.grub.configurationLimit = 5;
  services.journald.settings.Journal.SystemMaxUse = "1G";
  services.prometheus.retentionTime = "30d";

  # 4 GB of RAM: compressed swap in RAM absorbs short spikes without writing
  # to the disk.
  zramSwap.enable = true;

  system.stateVersion = "26.11";
}
