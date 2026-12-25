{ lib, pkgs, ... }:

{
  boot = {
    supportedFilesystems = {
      zfs = lib.mkForce false;
    };
    loader = {
      generic-extlinux-compatible.enable = lib.mkForce false;
      raspberry-pi.bootloader = "kernel";
    };
    kernelPackages = pkgs.linuxPackages_latest;
  };

  hardware.deviceTree.enable = true;

  fileSystems."/" = {
    label = "NIXOS_SD";
    fsType = lib.mkForce "btrfs";
  };
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
}
