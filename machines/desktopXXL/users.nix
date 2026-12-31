# Users of this machine. vcanadi: system account, home-manager config, nix trust,
# and sway autologin.
{ ... }:
{
  users.users.vcanadi = {
    isNormalUser = true;
    linger = true;
    extraGroups = [ "networkmanager" "wheel" "kvm" "lp" "lpadmin" "dialout" ];
  };

  home-manager.users.vcanadi = import ../../home.nix;

  nix.settings.trusted-users = [ "vcanadi" ];

  # Autologin into sway (see modules/sway.nix)
  services.greetd.settings.default_session.user = "vcanadi";
}
