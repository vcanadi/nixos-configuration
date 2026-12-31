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
  # The user is set per user, e.g. in users/vcanadi.nix.
  services.greetd = {
    enable = true;
    settings.default_session.command = "${pkgs.sway}/bin/sway";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-wlr xdg-desktop-portal-gtk ];
  };
}
