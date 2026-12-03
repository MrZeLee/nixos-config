{
  config,
  pkgs,
  lib,
  inputs,
  system,
  ...
}:
{
  environment.systemPackages = [
    inputs.agenix.packages."${system}".default
  ];

  # eMudhra intermediate CA key compromise (Oct 2026): distrust the roots that
  # signed the leaked intermediates. Drop once nixpkgs' cacert removes them.
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];

  # aerc against Stalwart; accounts.conf is an agenix secret so the mail
  # domain stays out of this public repo. Decrypted with the host key and
  # linked into ~ by home-manager (a home-owned dir, unlike agenix's mkdir).
  age.secrets.aerc-accounts = {
    file = ../../secrets/aerc-accounts.conf.age;
    owner = "mrzelee";
  };
  age.secrets.vdirsyncer-config = {
    file = ../../secrets/vdirsyncer-config.age;
    owner = "mrzelee";
  };

  home-manager.users.mrzelee =
    {
      config,
      osConfig,
      lib,
      pkgs,
      ...
    }:
    {
      programs.aerc.enable = true;
      xdg.configFile."aerc/accounts.conf".source =
        config.lib.file.mkOutOfStoreSymlink osConfig.age.secrets.aerc-accounts.path;

      # Contacts: vdirsyncer <-> Stalwart CardDAV, edited with khard.
      home.packages = [
        pkgs.khard
        pkgs.vdirsyncer
      ];
      services.vdirsyncer.enable = true;
      xdg.configFile."vdirsyncer/config".source =
        config.lib.file.mkOutOfStoreSymlink osConfig.age.secrets.vdirsyncer-config.path;
      # The timer doesn't get the login PATH, and password.fetch runs `pass`.
      # Never prompt: a pinentry nobody can answer (behind hyprlock on autologin hosts) blocks
      # all other gpg use; sync just skips until the agent is unlocked.
      systemd.user.services.vdirsyncer.Service.Environment = [
        "PATH=${lib.makeBinPath [ pkgs.pass ]}"
        "PASSWORD_STORE_GPG_OPTS=--pinentry-mode=cancel"
      ];
      # sync refuses to run until discover has; `yes` answers its create-local-collection prompt.
      systemd.user.services.vdirsyncer.Service.ExecStartPre =
        "${pkgs.runtimeShell} -c '${pkgs.coreutils}/bin/yes | ${pkgs.vdirsyncer}/bin/vdirsyncer discover'";
    };
}
