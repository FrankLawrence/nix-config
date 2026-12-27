# The devices shown on the dashboard. `null` or an empty list shows a
# "not connected yet" placeholder. Look the names up in Home Assistant under
# Settings > Devices & services > Entities.
#
# People, weather locations, to-do lists, FRITZ!Box and AdGuard are found
# automatically.
{
  # RGB light, paired over Matter, e.g. "light.living_room"
  light = null;

  # `image` is the name of a picture in ./images
  speakers = [
    # { name = "HomePod mini"; entity = "media_player.homepod_mini"; image = "homepod-mini"; }
    # { name = "Klipsch"; entity = "media_player.klipsch"; image = "klipsch"; }
  ];

  # Samsung TV: { player = "media_player.tv"; remote = "remote.tv"; }
  tv = null;

  # Fronius Wattpilot. `battery` comes from the car, not the charger.
  # { charging = "switch.…"; power = "sensor.…"; current = "number.…"; mode = "select.…"; battery = null; }
  car = null;

  # Netatmo. Leave `light` out for the indoor camera.
  cameras = [
    {
      name = "Outdoor west";
      entity = null;
      light = null;
    }
    {
      name = "Outdoor south";
      entity = null;
      light = null;
    }
    {
      name = "Indoor";
      entity = null;
    }
  ];

  # OctoPrint
  # { state = "sensor.…"; progress = "sensor.…"; finish = "sensor.…"; nozzle = "sensor.…"; bed = "sensor.…"; pause = "button.…"; resume = "button.…"; stop = "button.…"; }
  printer = null;

  # e.g. [ "calendar.family" ]
  calendars = [ ];
}
