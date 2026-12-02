{config, ...}: let
  inherit (config.sops) secrets;
in {
  sops.secrets."slskd" = {
    group = "slskd";
    owner = "slskd";
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [config.heim.net.services.slskd.port];

  services.slskd = {
    enable = true;
    domain = null; # Disable nginx vhost
    openFirewall = true; # Only opens peer port

    environmentFile = secrets."slskd".path;
    # https://github.com/slskd/slskd/blob/master/config/slskd.example.yml
    settings = {
      remote_configuration = false;

      flags = {
        force_share_scan = false;
        no_config_watch = true;
        no_version_check = true;
      };

      directories = {
        downloads = "/storage/data01/slskd/downloads";
        incomplete = "/storage/data01/slskd/incomplete";
      };

      shares = {
        directories = ["/storage/sb01/music"];
        filters = ["\\.ini$" "Thumbs\\.db$" "\\.DS_Store$" "\\.nfo$"];
      };

      # All durations are in minutes
      retention = {
        files.complete = 1440;
        search = 1152;
        transfers = {
          download = {
            errored = 1152;
            succeeded = 1152;
          };
          upload = {
            errored = 14400;
            succeeded = 43200;
          };
        };
      };

      transfers = {
        download = {
          slots = 100;
          speed_limit = 100000;
        };
        upload = {
          slots = 50;
          speed_limit = 100000;
          limits = {
            queued = {
              files = 500;
              megabytes = 10000;
            };
            daily = null;
            weekly = {
              failures = 100;
              files = 5000;
              megabytes = 50000;
            };
          };
        };
        groups.leechers.upload = {
          slots = 10;
          speed_limit = 50000;
          limits = {
            queued = {
              files = 50;
              megabytes = 5000;
            };
            daily = null;
            weekly = {
              failures = 20;
              files = 500;
              megabytes = 10000;
            };
          };
        };
      };

      web = {
        ip_address = config.heim.net.services.slskd.ip;
        port = config.heim.net.services.slskd.port;
      };
    };
  };

  systemd = {
    services.slskd = {
      after = ["storage-sb01-music.mount"];
      serviceConfig = {
        CPUWeight = 20;
        IOSchedulingClass = "idle";
        IOWeight = 10;
        Nice = 19;
      };
    };

    tmpfiles.rules = [
      "d /storage/data01/slskd            0755 slskd slskd -"
      "d /storage/data01/slskd/downloads  0755 slskd slskd -"
      "d /storage/data01/slskd/incomplete 0755 slskd slskd 7d"
    ];
  };

  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/slskd";
      group = "slskd";
      mode = "0700";
      user = "slskd";
    }
  ];
}
