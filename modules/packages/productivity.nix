{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Terminal emulator
    kitty

    # Git workflow tools
    gh
    gitlint
    act
  ];
}
