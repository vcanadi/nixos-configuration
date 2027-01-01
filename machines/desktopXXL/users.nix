# Users of this machine. `user`: system account, home-manager config, nix trust,
# and sway autologin.
{ config, ... }:
let
  user = "zver";
in
{
  users.users.${user} = {
    isNormalUser = true;
    linger = true;
    extraGroups = [ "networkmanager" "wheel" "kvm" "lp" "lpadmin" "dialout" ];
  };

  home-manager.users.${user} = import ../../home.nix;

  # root's home-manager config comes from configuration.nix; add the identity
  # here so commits in /etc/nixos keep the same author, and the key to push with.
  home-manager.users.root.programs.git.settings = {
    user = {
      name = "Vito Canadi";
      email = "vito.canadi@gmail.com";
    };
    # A string, not a Nix path: a path could copy the key into the Nix store.
    core.sshCommand = "ssh -i ${config.users.users.${user}.home}/.ssh/${user}-gh -o IdentitiesOnly=yes";
  };

  nix.settings.trusted-users = [ user ];

  # Autologin into sway (see modules/sway.nix)
  services.greetd.settings.default_session.user = user;
}
