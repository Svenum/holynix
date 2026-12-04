{ lib, pkgs, ... }:

{
  boot = {
    supportedFilesystems = {
      zfs = lib.mkForce false;
    };
    loader = {
      raspberry-pi.bootloader = "kernel";
    };
    #kernelPackages = lib.mkForce pkgs.linuxPackages_rpi4;
  };

  hardware.deviceTree.enable = true;

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
}
