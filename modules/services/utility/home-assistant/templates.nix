# button-card templates: the look shared by the dashboard's own cards
let
  base = {
    show_name = false;
    show_icon = false;
    show_state = false;
    show_label = false;
    tap_action.action = "none";
    hold_action.action = "none";
  };

  # A card whose whole content is the custom field `body`
  body =
    card:
    base
    // {
      styles = {
        card = card ++ [
          { font-size = "14px"; }
          { line-height = "1.45"; }
        ];
        grid = [
          { grid-template-areas = ''"body"''; }
          { grid-template-columns = "minmax(0, 1fr)"; }
        ];
        custom_fields.body = [
          { justify-self = "stretch"; }
          { min-width = "0"; }
        ];
      };
    };
in
{
  panel = body [ { padding = "18px 20px"; } ];

  bare = body [
    { padding = "0"; }
    { background = "none"; }
    { overflow = "visible"; }
  ];

  hero = base // {
    styles = {
      card = [
        { padding = "0"; }
        { height = "clamp(220px, 32vw, 460px)"; }
        { background = "var(--dash-raised)"; }
        { container-type = "inline-size"; }
      ];
      custom_fields.body = [
        { position = "absolute"; }
        { inset = "0"; }
      ];
      custom_fields.clock = [
        { position = "absolute"; }
        { left = "24px"; }
        { top = "18px"; }
        { pointer-events = "none"; }
      ];
    };
  };

  player = body [ { padding = "18px 20px"; } ] // {
    styles = {
      card = [ { padding = "18px 20px"; } ];
      grid = [
        { grid-template-areas = ''"body body body body body" ". previous play next ."''; }
        { grid-template-columns = "1fr auto auto auto 1fr"; }
        { row-gap = "14px"; }
        { column-gap = "10px"; }
        { align-items = "center"; }
      ];
      custom_fields.body = [
        { justify-self = "stretch"; }
        { min-width = "0"; }
      ];
    };
  };

  round = base // {
    show_icon = true;
    styles = {
      card = [
        { width = "48px"; }
        { height = "48px"; }
        { padding = "0"; }
        { border-radius = "24px"; }
        { background = "var(--dash-raised)"; }
      ];
      icon = [
        { width = "24px"; }
        { color = "var(--primary-text-color)"; }
      ];
    };
  };

  action = base // {
    show_name = true;
    show_icon = true;
    styles = {
      card = [
        { padding = "14px 4px"; }
        { min-height = "76px"; }
      ];
      icon = [
        { width = "24px"; }
        { color = "var(--primary-text-color)"; }
      ];
      name = [
        { font-size = "14px"; }
        { font-weight = "500"; }
        { margin-top = "6px"; }
      ];
    };
  };

  swatch = base // {
    styles = {
      card = [
        { height = "44px"; }
        { padding = "0"; }
        {
          background = "[[[ return `radial-gradient(circle, \${variables.color} 0 14px, var(--ha-card-background) 15px)`; ]]]";
        }
      ];
    };
  };

  title = base // {
    show_name = true;
    styles = {
      card = [
        { padding = "4px"; }
        { background = "none"; }
      ];
      name = [
        { justify-self = "start"; }
        { font-size = "16px"; }
        { font-weight = "500"; }
      ];
    };
  };

  # Shown for everything that is not connected yet
  placeholder = base // {
    show_name = true;
    show_icon = true;
    show_label = true;
    styles = {
      card = [
        { padding = "18px 20px"; }
        { min-height = "84px"; }
      ];
      grid = [
        { grid-template-areas = ''"i n" "i l"''; }
        { grid-template-columns = "44px 1fr"; }
        { column-gap = "14px"; }
      ];
      img_cell = [
        { width = "44px"; }
        { height = "44px"; }
        { border-radius = "14px"; }
        { background = "var(--dash-raised)"; }
      ];
      icon = [
        { width = "22px"; }
        { color = "var(--secondary-text-color)"; }
      ];
      name = [
        { justify-self = "start"; }
        { align-self = "end"; }
        { font-size = "16px"; }
        { font-weight = "500"; }
      ];
      label = [
        { justify-self = "start"; }
        { align-self = "start"; }
        { font-size = "13px"; }
        { color = "var(--secondary-text-color)"; }
      ];
    };
  };
}
