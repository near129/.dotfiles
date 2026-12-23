{ lib, pkgs, ... }:
let
  sccacheConfigPath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "Library/Application Support/Mozilla.sccache/config"
    else
      ".config/sccache/config";
in
{
  home.packages = [ pkgs.sccache ];
  home.file.${sccacheConfigPath}.source = (pkgs.formats.toml { }).generate "sccache-config" {
    cache.disk.size = 64 * 1024 * 1024 * 1024; # 64 GiB
  };
  programs.cargo = {
    enable = true;
    package = null; # provided by rustup
    settings.build.rustc-wrapper = lib.getExe pkgs.sccache;
  };
}
