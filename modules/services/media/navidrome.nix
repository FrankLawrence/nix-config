{ config, lib, ... }:
lib.mkIf config.services.navidrome.enable {
  users.users.navidrome = {
    extraGroups = [ "media" ];
  };

  age.secrets.navidrome = {
    file = ../../../secrets/navidrome.age;
    owner = "navidrome";
    group = "navidrome";
  };

  services.navidrome = {
    environmentFile = config.age.secrets.navidrome.path;
    settings = {
      MusicFolder = "/srv/music";
      # Port = 5001;
      Port = 2000;
      Scanner.Schedule = "@every 1h";
      Address = "127.0.0.1";
      DataFolder = "/var/lib/navidrome";
      CacheFolder = "/var/cache/navidrome";
      LogLevel = "info";
      BaseUrl = "https://navidrome.wurt.net";
      Agents = "lastfm,listenbrainz";
      Backup = {
        Path = "/home/frank/backup/";
        Schedule = "0 0 * * *";
        Count = 5;
      };
      ExtAuth = {
        TrustedSources = "127.0.0.1/32";
        UserHeader = "Remote-User"; # set by tinyauth through caddy
      };
      DefaultTheme = "Dark";
      Prometheus = {
        Enabled = true;
        MetricsPath = "/metrics_internal";
      };
    };
  };

  custom.glance.monitoredSites = lib.mkIf config.services.navidrome.enable [{
    title = "Navidrome";
    url = "https://navidrome.wurt.net";
    check-url = "http://127.0.0.1:2000";
    icon = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/navidrome.svg";
  }];
}
