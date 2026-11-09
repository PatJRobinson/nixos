{
  enableObs,
  pkgs,
  ...
}: {
  programs.obs-studio =
    if !enableObs
    then {enable = false;}
    else {
      enable = true;

      package = (
        pkgs.obs-studio.override {
          cudaSupport = true;
        }
      );

      plugins = with pkgs.obs-studio-plugins; [
        obs-backgroundremoval
        obs-pipewire-audio-capture
      ];
    };
}
