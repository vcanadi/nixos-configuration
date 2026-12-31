# Users of this machine. vcanadi: system account, home-manager config, nix trust,
# and sway autologin.
{ ... }:
let
  gitUser = {
    name = "Vito Canadi";
    email = "vito.canadi@gmail.com";
  };
in
{
  users.users.vcanadi = {
    isNormalUser = true;
    linger = true;
    extraGroups = [ "networkmanager" "wheel" "kvm" "lp" "lpadmin" "dialout" ];
  };

  home-manager.users.vcanadi = {
    imports = [ ../../home.nix ];
    programs.git.settings.user = gitUser;
  };
  # root's home-manager config comes from configuration.nix; add the identity
  # here so commits in /etc/nixos keep the same author.
  home-manager.users.root.programs.git.settings.user = gitUser;

  nix.settings.trusted-users = [ "vcanadi" ];

  # Autologin into sway (see modules/sway.nix)
  services.greetd.settings.default_session.user = "vcanadi";
}
