{ pkgs, ... }:
{
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      wl-clipboard
      wlr-randr
      grim
      slurp
      brightnessctl
      swaylock
      bemenu
    ];
  };

  # Autologin directly into sway — no greeter UI.
  # The autologin user is set per machine, in machines/<machine>/users.nix.
  services.greetd = {
    enable = true;
    settings.default_session.command = "${pkgs.sway}/bin/sway";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-wlr xdg-desktop-portal-gtk ];
  };
}
