{
  pkgs,
  config,
  lib,
  ...
}: let
  storePath = "/persist${config.home.homeDirectory}/.local/share/gopass/stores/root";

  gopass = pkgs.gopass.override {gnupg = config.programs.gpg.package;};
  gopass-jsonapi = pkgs.gopass-jsonapi.override {
    gnupg = config.programs.gpg.package;
    inherit gopass;
  };
in {
  programs.gpg.package = pkgs.gnupg_25_experimental;

  home = {
    packages = [gopass gopass-jsonapi];

    file = {
      ".config/gopass/config".text = ''
        [mounts]
            path = ${storePath}
      '';
    };

    activation = let
      cmd = ''echo "Y" | ${gopass-jsonapi}/bin/gopass-jsonapi configure --browser firefox --global=false --path=${config.home.homeDirectory}/.config/gopass --print=false'';
    in {
      gopassBrowser = lib.hm.dag.entryAfter ["writeBoundary"] ''
        if [ -d "${storePath}/.git" ]; then
          run --quiet ${cmd}
        else
          warnEcho "Skipping, password store not initialized."
        fi
      '';
    };
  };
}
