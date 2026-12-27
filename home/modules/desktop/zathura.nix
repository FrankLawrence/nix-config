{
  programs.zathura = {
    enable = true;
    options = {
      # https://github.com/rose-pine/rose-pine-theme
      default-bg =                  "#191724";
      default-fg =                  "#e0def4";
      statusbar-fg =                "#e0def4";
      statusbar-bg =                "#555169";
      inputbar-bg =                 "#6e6a86";
      inputbar-fg =                 "#ebbcba";
      notification-bg =             "#e0def4";
      notification-fg =             "#555169";
      notification-error-bg =       "#f6c177";
      notification-error-fg =       "#555169";
      notification-warning-bg =     "#ebbcba";
      notification-warning-fg =     "#555169";
      highlight-color =             "rgba(0xeb, 0xbc, 0xba, 0.5)";
      highlight-active-color =      "rgba(0xeb, 0x6f, 0x92, 0.5)";
      completion-bg =               "#6e6a86";
      completion-fg =               "#ebbcba";
      completion-highlight-fg =     "#26233a";
      completion-highlight-bg =     "#ebbcba";
      recolor-lightcolor =          "#191724";
      recolor-darkcolor =           "#e0def4";
      recolor =                     "false";
      recolor-keephue =             "false";
    };
  };
}

final: prev: rec {
  zathuraPkgs = rec {
    inherit
      (prev.zathuraPkgs)
      gtk
      zathura_djvu
      zathura_pdf_poppler
      zathura_ps
      zathura_core
      zathura_cb
      ;

    zathura_pdf_mupdf = prev.zathuraPkgs.zathura_pdf_mupdf.overrideAttrs (o: {
      patches = [./fix-fz_search_stext_page.patch];
    });

    zathuraWrapper = prev.zathuraPkgs.zathuraWrapper.overrideAttrs (o: {
      paths = [
        zathura_core.man
        zathura_core.dev
        zathura_core.out
        zathura_djvu
        zathura_ps
        zathura_cb
        zathura_pdf_mupdf
      ];
    });
  };

  zathura = zathuraPkgs.zathuraWrapper;
}
