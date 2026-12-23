{ lib, pkgs, ... }: {
  home.packages =
    with pkgs;
    [
      awscli2
      ffmpeg
      (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.cloud-run-proxy ])
      imagemagick
      k9s
      mermaid-cli
      # opencode
      pandoc
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [ claude-code ];
}
