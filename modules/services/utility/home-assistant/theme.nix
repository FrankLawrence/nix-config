let
  shared = {
    ha-font-family-body = "Poppins, system-ui, sans-serif";
    ha-card-border-radius = "20px";
    ha-card-border-width = "0px";
    ha-card-box-shadow = "none";
    ha-view-sections-column-gap = "16px";
    ha-section-grid-column-gap = "12px";
    ha-section-grid-row-gap = "12px";
    simple-swipe-card-pagination-bottom = "0px";
  };

  mode =
    {
      background,
      card,
      raised,
      line,
      text,
      muted,
      ok,
      warn,
    }:
    {
      primary-color = text;
      accent-color = text;
      text-primary-color = background;
      primary-background-color = background;
      secondary-background-color = raised;
      lovelace-background = background;
      card-background-color = card;
      ha-card-background = card;
      primary-text-color = text;
      secondary-text-color = muted;
      divider-color = raised;
      outline-color = line;
      success-color = ok;
      warning-color = warn;
      state-icon-color = text;
      state-active-color = text;
      state-media_player-active-color = text;
      ha-color-fill-primary-loud-resting = text;
      ha-color-on-primary-loud = background;
      ha-color-fill-primary-normal-resting = raised;
      ha-color-fill-primary-normal-hover = line;
      ha-color-on-primary-normal = text;
      navbar-primary-color = text;
      navbar-background-color = card;
      app-header-background-color = background;
      app-header-text-color = text;
      sidebar-background-color = background;
      sidebar-text-color = text;
      sidebar-icon-color = muted;
      sidebar-selected-text-color = text;
      sidebar-selected-icon-color = text;
      # Used by the dashboard's own cards
      dash-raised = raised;
      dash-line = line;
    };
in
{
  graphite = shared // {
    modes = {
      dark = mode {
        background = "#0e0e0f";
        card = "#19191b";
        raised = "#262628";
        line = "#5a5a5f";
        text = "#f4f4f5";
        muted = "#a8a8ad";
        ok = "#6fcf97";
        warn = "#ff9d7a";
      };
      light = mode {
        background = "#f1f1f2";
        card = "#ffffff";
        raised = "#ececee";
        line = "#8c8c91";
        text = "#161617";
        muted = "#5a5a5f";
        ok = "#1c6b48";
        warn = "#a83a17";
      };
    };
  };
}
