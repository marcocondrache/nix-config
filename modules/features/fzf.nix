{
  flake.modules.homeManager.fzf =
    { lib, pkgs, ... }:
    let
      fd = "${lib.getExe pkgs.fd} --hidden --exclude .git";
    in
    {
      programs.fzf = {
        enable = true;
        enableFishIntegration = true;
        defaultOptions = [ "--color 16" ];
        historyWidget.command = "";
        defaultCommand = "${fd} --type f";
        fileWidget.command = "${fd} --type f";
        changeDirWidget.command = "${fd} --type d";
      };
    };
}
