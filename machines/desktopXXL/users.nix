# Users of this machine. zver: system account, home-manager config, nix trust,
# and sway autologin.
{ ... }:
{
  users.users.zver = {
    isNormalUser = true;
    linger = true;
    extraGroups = [ "networkmanager" "wheel" "kvm" "lp" "lpadmin" "dialout" ];
  };

  home-manager.users.zver = import ../../home.nix;

  nix.settings.trusted-users = [ "zver" ];

  # Autologin into sway (see modules/sway.nix)
  services.greetd.settings.default_session.user = "zver";
}
