# modules/fish.nix

{ pkgs, ... }:

{
  enable = true;

  interactiveShellInit = ''
    set fish_greeting

    fish_vi_key_bindings
  '';

  shellAbbrs = {
    g = "git";
    ga = "git add";
    gc = "git commit";
    gp = "git push";

    v = "nvim";

    ls = "eza";
    ll = "eza -la";
  };

  plugins = [
    {
      name = "autopair";
      src = pkgs.fishPlugins.autopair.src;
    }
  ];
}
