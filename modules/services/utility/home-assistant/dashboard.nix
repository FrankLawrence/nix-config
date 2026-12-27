# The dashboards as plain attribute sets: `home` for everyone, `network` for admins.
# Views use Home Assistant's own sections layout, so phone and desktop share one definition.
{
  lib,
  # ./entities.nix
  entities,
  # Name -> URL of every picture in ./images
  images,
}:
let
  inherit (lib) optional;

  js = name: "[[[\n${builtins.readFile (./js + "/${name}.js")}\n]]]";

  # ── Building blocks ────────────────────────────────────────────────────────
  full = {
    columns = "full";
    rows = "auto";
  };
  # Half of a double-width section on desktop, full width on a phone
  half = {
    columns = 12;
    rows = "auto";
  };

  # Equally wide cards next to each other, on every screen
  row = cards: {
    type = "grid";
    columns = builtins.length cards;
    square = false;
    inherit cards;
    grid_options = full;
  };

  # HTML made by a script in ./js, redrawn when an entity it reads changes
  scripted =
    name: args:
    {
      type = "custom:button-card";
      template = "panel";
      custom_fields.body = js name;
      grid_options = full;
    }
    // args;

  placeholder = title: icon: text: {
    type = "custom:button-card";
    template = "placeholder";
    name = title;
    label = text;
    inherit icon;
    grid_options = full;
  };

  heading = text: {
    type = "heading";
    heading = text;
  };

  button = name: icon: action: {
    type = "custom:button-card";
    template = "action";
    inherit name icon;
    tap_action = action;
    grid_options = full;
  };

  call = action: entity: data: {
    action = "call-service";
    service = action;
    target.entity_id = entity;
    inherit data;
  };

  section = span: cards: {
    type = "grid";
    column_span = span;
    inherit cards;
  };

  # auto-entities: `card` filled with everything that matches `include`
  matching = include: exclude: card: {
    type = "custom:auto-entities";
    inherit card;
    filter = { inherit include exclude; };
    sort.method = "friendly_name";
    show_empty = false;
    grid_options = full;
  };

  unavailable = [
    { state = "unavailable"; }
    { state = "unknown"; }
  ];

  home = path: "/dashboard-home/${path}";

  navigation = {
    type = "custom:navbar-card";
    desktop = {
      position = "left";
      mode = "docked";
      show_labels = true;
    };
    mobile = {
      mode = "docked";
      show_labels = true;
      safe_area = true;
    };
    routes = [
      {
        url = home "home";
        icon = "mdi:home-outline";
        label = "Home";
      }
      {
        url = home "family";
        icon = "mdi:map-marker-outline";
        label = "Family";
      }
      {
        url = home "cameras";
        icon = "mdi:cctv";
        label = "Cameras";
      }
      {
        url = home "media";
        icon = "mdi:music-note-outline";
        label = "Media";
      }
      {
        url = home "lists";
        icon = "mdi:format-list-checks";
        label = "Lists";
      }
      {
        icon = "mdi:dots-horizontal";
        label = "More";
        tap_action.action = "open-popup";
        popup = [
          {
            url = home "printer";
            icon = "mdi:printer-3d-nozzle-outline";
            label = "3D printer";
          }
          {
            url = "/dashboard-network/network";
            icon = "mdi:wifi";
            label = "Network";
            hidden = "[[[ return !user.is_admin; ]]]";
          }
          {
            url = "/config/dashboard";
            icon = "mdi:cog-outline";
            label = "Settings";
            hidden = "[[[ return !user.is_admin; ]]]";
          }
          {
            url = "/profile/general";
            icon = "mdi:account-outline";
            label = "Profile";
          }
        ];
      }
    ];
  };

  dashboard = title: views: {
    inherit title views;
    button_card_templates = import ./templates.nix;
    # Navigation is the bar above. Add ?disable_km to the address to get Home
    # Assistant's own header and sidebar back.
    kiosk_mode = {
      hide_header = true;
      hide_sidebar = true;
    };
  };

  view = path: title: sections: {
    inherit path title;
    type = "sections";
    max_columns = 3;
    theme = "graphite";
    sections = sections ++ [ (section 1 [ navigation ]) ];
  };

  # ── Living room ────────────────────────────────────────────────────────────
  hero = scripted "hero" (
    {
      template = "hero";
      variables = {
        inherit images;
        inherit (entities) light;
      };
      custom_fields = {
        body = js "hero";
        # A card with a timer ignores entity changes, so the clock is its own
        clock.card = {
          type = "custom:button-card";
          template = "bare";
          update_timer = "15s";
          variables = { inherit images; };
          custom_fields.body = js "clock";
        };
      };
    }
    // lib.optionalAttrs (entities.light != null) {
      entity = entities.light;
      tap_action.action = "toggle";
      hold_action.action = "more-info";
    }
  );

  turnOn = call "light.turn_on" entities.light;

  swatch = color: {
    type = "custom:button-card";
    template = "swatch";
    variables.color = "rgb(${lib.concatMapStringsSep "," toString color})";
    tap_action = turnOn { rgb_color = color; };
  };

  lightControls =
    if entities.light == null then
      [ (placeholder "Living room light" "mdi:lightbulb-outline" "Not connected yet") ]
    else
      [
        {
          type = "tile";
          entity = entities.light;
          name = "Living room";
          features = [ { type = "light-brightness"; } ];
          grid_options = full;
        }
        (row (
          map swatch [
            [
              255
              207
              138
            ]
            [
              243
              241
              255
            ]
            [
              255
              154
              60
            ]
            [
              255
              98
              80
            ]
            [
              255
              110
              168
            ]
            [
              162
              116
              255
            ]
            [
              90
              141
              255
            ]
            [
              102
              221
              146
            ]
          ]
        ))
        (row [
          (button "Bright" "mdi:white-balance-sunny" (turnOn {
            brightness_pct = 100;
            rgb_color = [
              243
              241
              255
            ];
          }))
          (button "Cozy" "mdi:sofa-outline" (turnOn {
            brightness_pct = 45;
            rgb_color = [
              255
              154
              60
            ];
          }))
          (button "Movie" "mdi:television" (turnOn {
            brightness_pct = 20;
            rgb_color = [
              162
              116
              255
            ];
          }))
          (button "Night" "mdi:weather-night" (call "light.turn_off" entities.light { }))
        ])
      ];

  # ── Weather, music, car, printer ───────────────────────────────────────────
  # Every weather location that is set up, one per swipe
  weather =
    matching
      [
        {
          domain = "weather";
          options = {
            type = "weather-forecast";
            forecast_type = "daily";
            forecast_slots = 5;
          };
        }
      ]
      [ ]
      {
        type = "custom:simple-swipe-card";
        show_pagination = true;
        loop_mode = "infinite";
      }
    // {
      card_param = "cards";
    };

  mediaButton = icon: service: {
    type = "custom:button-card";
    template = "round";
    inherit icon;
    variables.speakers = entities.speakers;
    tap_action = call service (js "current-speaker") { };
  };

  nowPlaying =
    if entities.speakers == [ ] then
      placeholder "Music" "mdi:music-note-outline" "No speakers connected yet"
    else
      {
        type = "custom:button-card";
        template = "player";
        variables = {
          inherit images;
          inherit (entities) speakers;
        };
        custom_fields = {
          body = js "now-playing";
          previous.card = mediaButton "mdi:skip-previous" "media_player.media_previous_track";
          play.card = mediaButton "mdi:play-pause" "media_player.media_play_pause";
          next.card = mediaButton "mdi:skip-next" "media_player.media_next_track";
        };
        grid_options = full;
      };

  car =
    if entities.car == null then
      [ (placeholder "Car" "mdi:car-electric-outline" "Wattpilot not connected yet") ]
    else
      [
        (scripted "car" {
          variables = {
            inherit images;
            inherit (entities) car;
          };
        })
        {
          type = "entities";
          entities = [
            {
              entity = entities.car.charging;
              name = "Charging";
            }
            {
              entity = entities.car.mode;
              name = "Mode";
            }
            {
              entity = entities.car.current;
              name = "Charging current";
            }
          ];
          grid_options = full;
        }
      ];

  printerCard =
    compact:
    scripted "printer" {
      variables = {
        inherit images compact;
        inherit (entities) printer;
      };
      tap_action = {
        action = "navigate";
        navigation_path = home "printer";
      };
    };

  shopping = {
    type = "todo-list";
    entity = "todo.shopping_list";
    title = "Shopping";
    grid_options = full;
  };

  calendar =
    initialView:
    if entities.calendars == [ ] then
      placeholder "Family calendar" "mdi:calendar-blank-outline" "Not connected yet"
    else
      {
        type = "calendar";
        initial_view = initialView;
        entities = entities.calendars;
        grid_options = full;
      };

  # ── Cameras ────────────────────────────────────────────────────────────────
  camera =
    cam:
    if cam.entity == null then
      [ (placeholder cam.name "mdi:cctv" "Not connected yet") ]
    else
      [
        {
          type = "picture-entity";
          inherit (cam) entity name;
          camera_view = "live";
          show_state = false;
          grid_options = full;
        }
      ]
      ++ optional ((cam.light or null) != null) (
        row (
          map
            (
              mode:
              button mode.name mode.icon (
                call "netatmo.set_camera_light" cam.light { camera_light_mode = mode.value; }
              )
            )
            [
              {
                name = "Off";
                icon = "mdi:lightbulb-off-outline";
                value = "off";
              }
              {
                name = "Auto";
                icon = "mdi:motion-sensor";
                value = "auto";
              }
              {
                name = "On";
                icon = "mdi:lightbulb-on-outline";
                value = "on";
              }
            ]
        )
      );
in
{
  home = dashboard "Home" [
    (view "home" "Home" [
      (section 2 (
        [
          (scripted "people" {
            template = "bare";
            tap_action = {
              action = "navigate";
              navigation_path = home "family";
            };
          })
          hero
        ]
        ++ lightControls
        ++ [
          (nowPlaying // { grid_options = half; })
          (weather // { grid_options = half; })
        ]
      ))
      (section 1 (
        car
        ++ optional (entities.printer != null) (
          printerCard true
          // {
            visibility = [
              {
                condition = "state";
                entity = entities.printer.state;
                state = [
                  "Printing"
                  "Paused"
                  "Pausing"
                ];
              }
            ];
          }
        )
        ++ [
          (calendar "listWeek")
          shopping
        ]
      ))
    ])

    (view "family" "Family" [
      (section 2 [
        (
          matching [ { domain = "person"; } ] [ ] {
            type = "map";
            default_zoom = 13;
            hours_to_show = 12;
            theme_mode = "auto";
          }
          // {
            grid_options = {
              columns = "full";
              rows = 8;
            };
          }
        )
        (heading "Today")
        (matching [ { domain = "person"; } ] [ ] {
          type = "history-graph";
          hours_to_show = 24;
        })
      ])
      (section 1 [
        (heading "Where everyone is")
        (scripted "people-list" { })
        (button "Trips in Dawarich" "mdi:map-clock-outline" {
          action = "url";
          url_path = "https://dawarich.wurt.net";
        })
      ])
    ])

    (view "cameras" "Cameras" (map (cam: section 1 (camera cam)) entities.cameras))

    (view "media" "Media" [
      (section 1 [
        (heading "Now playing")
        nowPlaying
      ])
      (section 1 (
        [ (heading "Speakers") ]
        ++ (
          if entities.speakers == [ ] then
            [ (placeholder "Speakers" "mdi:speaker" "Not connected yet") ]
          else
            map (speaker: {
              type = "tile";
              inherit (speaker) entity name;
              features = [ { type = "media-player-volume-slider"; } ];
              grid_options = full;
            }) entities.speakers
        )
      ))
      (section 1 [
        (heading "Samsung TV")
        (
          if entities.tv == null then
            placeholder "TV remote" "mdi:remote-tv" "Not connected yet"
          else
            {
              type = "custom:universal-remote-card";
              platform = "Samsung TV";
              remote_id = entities.tv.remote;
              media_player_id = entities.tv.player;
              rows = [
                [
                  "power"
                  "source"
                  "volume_mute"
                ]
                [ "navigation_buttons" ]
                [
                  "back"
                  "home"
                  "menu"
                ]
                [
                  "volume_down"
                  "volume_up"
                  "channel_down"
                  "channel_up"
                ]
                [
                  "n1"
                  "n2"
                  "n3"
                ]
                [
                  "n4"
                  "n5"
                  "n6"
                ]
                [
                  "n7"
                  "n8"
                  "n9"
                ]
                [
                  "channel_previous"
                  "n0"
                  "guide"
                ]
              ];
              grid_options = full;
            }
        )
      ])
    ])

    (view "lists" "Lists" [
      (section 1 [ shopping ])
      (section 1 [
        # One list per person: add them as "Local to-do" lists
        (
          matching [
            {
              domain = "todo";
              options = {
                type = "vertical-stack";
                cards = [
                  {
                    type = "custom:button-card";
                    template = "title";
                    entity = "this.entity_id";
                  }
                  {
                    type = "todo-list";
                    entity = "this.entity_id";
                  }
                ];
              };
            }
          ] ([ { entity_id = "todo.shopping_list"; } ] ++ unavailable) { type = "vertical-stack"; }
          // {
            card_param = "cards";
            show_empty = true;
            "else" = placeholder "Tasks" "mdi:checkbox-marked-outline" "Add a to-do list per person";
          }
        )
      ])
      (section 1 [ (calendar "dayGridMonth") ])
    ])

    (view "printer" "3D printer" (
      if entities.printer == null then
        [
          (section 1 [
            (placeholder "Ender-3 V3 SE" "mdi:printer-3d-nozzle-outline" "Needs OctoPrint first")
          ])
        ]
      else
        [
          (section 2 [
            (printerCard false)
            (row [
              (button "Pause" "mdi:pause" (call "button.press" entities.printer.pause { }))
              (button "Resume" "mdi:play" (call "button.press" entities.printer.resume { }))
              (button "Stop" "mdi:stop" (
                call "button.press" entities.printer.stop { } // { confirmation.text = "Stop this print?"; }
              ))
            ])
          ])
          (section 1 [
            {
              type = "tile";
              entity = entities.printer.nozzle;
              name = "Nozzle";
              grid_options = full;
            }
            {
              type = "tile";
              entity = entities.printer.bed;
              name = "Bed";
              grid_options = full;
            }
          ])
        ]
    ))
  ];

  network = dashboard "Network" [
    (view "network" "Network" [
      (section 2 [
        (heading "Internet")
        (
          matching
            [
              {
                integration = "fritz";
                entity_id = "*_download_throughput";
              }
              {
                integration = "fritz";
                entity_id = "*_upload_throughput";
              }
            ]
            (
              [
                # The speed of the line itself, not the traffic
                { entity_id = "*_link_*"; }
                { entity_id = "*_max_*"; }
              ]
              ++ unavailable
            )
            {
              type = "custom:mini-graph-card";
              name = "Last 24 hours";
              hours_to_show = 24;
              points_per_hour = 4;
              line_width = 2;
              color_thresholds = [ ];
              line_color = [
                "#4a94d8"
                "#d07a2c"
              ];
              show = {
                labels = true;
                legend = true;
                fill = false;
              };
            }
          // {
            show_empty = true;
            "else" = placeholder "Internet" "mdi:wan" "Add the FRITZ!Box integration";
          }
        )
        (heading "FRITZ!Box and repeaters")
        (
          matching [
            {
              integration = "fritz";
              domain = "sensor";
            }
            {
              integration = "fritz";
              domain = "binary_sensor";
            }
          ] unavailable { type = "entities"; }
          // {
            show_empty = true;
            "else" = placeholder "Router" "mdi:router-wireless" "Add the FRITZ!Box integration";
          }
        )
      ])
      (section 1 [
        (heading "AdGuard Home")
        (
          matching [
            {
              integration = "adguard";
              domain = "switch";
            }
            {
              integration = "adguard";
              domain = "sensor";
            }
          ] unavailable { type = "entities"; }
          // {
            show_empty = true;
            "else" = placeholder "AdGuard Home" "mdi:shield-check-outline" "Add the AdGuard Home integration";
          }
        )
      ])
    ])
  ];
}
