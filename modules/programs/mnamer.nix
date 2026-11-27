{
  config,
  lib,
  pkgs,
  inputs,
  self,
  ...
}:

{
  flake.homeModules.common-utils =
    {
      config,
      pkgs,
      osConfig,
      lib,
      ...
    }:
    {

      options.programs.mnamer.enable = lib.mkEnableOption "mnamer";

      config = {

        programs.mnamer.enable = lib.mkDefault false;

        home.packages = lib.mkIf config.programs.mnamer.enable [ pkgs.mnamer ];

        # config file written to ~/.mnamer-v2.json
        # largely defaults, changed formatting to follow jellyfin standards
        home.file.".mnamer-v2.json" = {
          enable = config.programs.mnamer.enable;
          text = lib.generators.toJSON { } {
            "api_key_omdb" = null;
            "api_key_tmdb" = null;
            "api_key_tvdb" = null;
            "api_key_tvmaze" = null;
            "batch" = false;
            "episode_api" = "tvmaze";
            "episode_directory" = null;
            "episode_format" =
              "{series} [tvmazeid-{id_tvmaze}]/Season {season:2}/S{season:02}E{episode:02} - {title} ({date}).{extension}";
            "hits" = 5;
            "ignore" = [
              ".*sample.*"
              "^RARBG.*"
            ];
            "language" = "en";
            "lower" = false;
            "mask" = [
              ".avi"
              ".m4v"
              ".mp4"
              ".mkv"
              ".ts"
              ".wmv"
              ".srt"
              ".idx"
              ".sub"
            ];
            "movie_api" = "tmdb";
            "movie_directory" = null;
            "movie_format" =
              "{name} ({year}) [tmdbid-{id_tmdb}]/{name} ({year}) [tmdbid-{id_tmdb}].{extension}";
            "no_guess" = false;
            "no_overwrite" = false;
            "no_style" = false;
            "recurse" = false;
            "replace_after" = {
              "&" = "and";
              ";" = ";";
              "@" = "at";
            };
            "replace_before" = { };
            "scene" = false;
            "verbose" = false;
          };

        };

      };

    };
}
