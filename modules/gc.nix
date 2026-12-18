{ config, lib, pkgs, ... }:

let
  retention = "7d";
  nixPackage =
    if config.nix.enable && config.nix.package != null then config.nix.package else pkgs.nix;
in
{
  # Automatic garbage collection of old home-manager generations
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than ${retention}";
  };

  # On Darwin the module passes `options` as ONE argv element, so nix-collect-garbage sees
  # '--delete-older-than 7d' as an unknown flag and exits without collecting anything
  # (launchd still reports 0). Pass flag and value as separate arguments instead.
  launchd.agents.nix-gc.config.ProgramArguments = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.mkForce [
      "${nixPackage}/bin/nix-collect-garbage"
      "--delete-older-than"
      retention
    ]
  );
}
