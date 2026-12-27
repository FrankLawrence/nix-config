{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.home-assistant;

  # Pictures dropped into ./home-assistant/images, as name -> URL. The hash
  # makes browsers fetch a picture again after it changed.
  imageDir = ./home-assistant/images;
  images = lib.mapAttrs' (
    file: _:
    lib.nameValuePair (lib.head (lib.splitString "." file)) "/local/dashboard/images/${file}?${
      lib.substring 0 8 (builtins.hashFile "sha256" (imageDir + "/${file}"))
    }"
  ) (lib.filterAttrs (file: _: !lib.hasSuffix ".md" file) (builtins.readDir imageDir));

  dashboards = import ./home-assistant/dashboard.nix {
    inherit lib images;
    entities = import ./home-assistant/entities.nix;
  };
  # JSON is valid YAML
  dashboardFile =
    name: "${pkgs.writeText "dashboard-${name}.yaml" (builtins.toJSON dashboards.${name})}";

  # Served by Home Assistant under /local/dashboard
  assets = pkgs.linkFarm "home-assistant-dashboard" {
    images = imageDir;
    fonts = "${pkgs.poppins}/share/fonts/truetype";
    "fonts.js" = ./home-assistant/fonts.js;
  };
in
lib.mkIf cfg.enable {
  services.home-assistant = {
    config = {
      http = {
        server_host = [
          "::1"
          "127.0.0.1"
        ];
        server_port = 4020;
        trusted_proxies = [
          "::1"
          "127.0.0.1"
        ];
        use_x_forwarded_for = true;
      };
      # Phone app, history, energy and the other standard features
      default_config = { };
      frontend = {
        themes = import ./home-assistant/theme.nix;
        extra_module_url = [ "/local/dashboard/fonts.js" ];
      };
      lovelace.dashboards = {
        dashboard-home = {
          mode = "yaml";
          title = "Home";
          icon = "mdi:home-outline";
          filename = dashboardFile "home";
        };
        # Hidden from everyone else, but not a security boundary: other users
        # can still read the entities themselves
        dashboard-network = {
          mode = "yaml";
          title = "Network";
          icon = "mdi:wifi";
          require_admin = true;
          filename = dashboardFile "network";
        };
      };
    };
    customLovelaceModules = with pkgs.home-assistant-custom-lovelace-modules; [
      auto-entities
      button-card
      kiosk-mode
      mini-graph-card
      navbar-card
      simple-swipe-card
      universal-remote-card
    ];
    extraComponents = [
      "analytics"
      "default_config"
      "esphome"
      "my"
      "shopping_list"
      "wled"
      "homekit"
      "apple_tv"
      "onvif"
      "met"
      "radio_browser"
      "google_translate"
      "adguard"
      "caldav"
      "fritz"
      "local_todo"
      "matter"
      "mealie"
      "music_assistant"
      "netatmo"
      "octoprint"
      "samsungtv"
      "thread"
    ];
  };

  systemd.services.home-assistant.preStart = lib.mkAfter ''
    ln -fns ${assets} "${cfg.configDir}/www/dashboard"
  '';

  # Lets Home Assistant control Matter lights that are also in Apple Home
  services.matter-server.enable = true;

  # Discovery replies come back as multicast, which the stateful firewall drops.
  # mDNS (zeroconf), SSDP, and the HomeKit bridge
  networking.firewall = {
    allowedUDPPorts = [
      5353
      1900
    ];
    allowedTCPPorts = [ 21063 ];
  };
}
