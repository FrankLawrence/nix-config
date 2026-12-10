{ pkgs, ... }:
{
  programs.beets = {
    enable = true;
    package = pkgs.python3.pkgs.toPythonApplication (pkgs.python3.pkgs.beets.override { pluginOverrides = { lyrics.enable = false; }; });
    settings = {
      directory = "/srv/music";
      library = "~/.local/share/beets/library.db";
      import = {
        copy = false;
        # move = true;     # move out of the inbox instead of copying
        # quiet = true;    # don't prompt; skip ambiguous matches
        # autotag = false;  # uncomment to trust existing tags, skip MusicBrainz
      };
      paths = {
        default = "$albumartist/$album%aunique{}/$track $title";
        comp = "Compilations/$album%aunique{}/$track $title";
        singleton = "$artist/Singles/$title";
      };
      plugins = [ "fromfilename" "musicbrainz" "lyrics" "fetchart" "embedart" "scrub" "duplicates" ];
      lyrics = {
        sources = [ "lrclib" ];
      };
    };
  };
}
