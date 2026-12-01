{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  environment.systemPackages = [pkgs.dix]; # nh requires it for diff on remote hosts

  sops.secrets."nix/signing-key" = lib.mkIf config.hostSpec.isDeployer {};

  nix = {
    # https://github.com/NixOS/nix/issues/2982
    channel.enable = false;

    gc = {
      automatic = true;
      dates = "*-*-01/2 00:00:00";
      options = "--delete-older-than 7d";
      persistent = true;
    };
    optimise = {
      automatic = true;
      dates = ["Mon *-*-* 00:00:00"];
      persistent = true;
    };

    settings = {
      auto-optimise-store = false;
      allowed-users = ["@wheel"];
      extra-substituters = lib.mkAfter [
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        (lib.trim (builtins.readFile "${inputs.secrets}/hosts/calcifer/nix-signing-key.pub"))
        (lib.trim (builtins.readFile "${inputs.secrets}/hosts/ponyo/nix-signing-key.pub"))
      ];
      secret-key-files = lib.mkIf config.hostSpec.isDeployer [
        config.sops.secrets."nix/signing-key".path
      ];

      connect-timeout = 5;
      log-lines = 25;
      max-silent-time = 600;
      warn-dirty = false;

      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
}
