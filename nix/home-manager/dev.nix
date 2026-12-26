{
  lib,
  pkgs,
  ...
}: {
  home.file.".prototools".source = ./.prototools;
  home.sessionPath = [
    "$HOME/.proto/tools/node/globals/bin"
    "$HOME/.proto/shims"
    "$HOME/.proto/bin"
  ];
  programs.zsh.sessionVariables = {
    PROTO_HOME = "$HOME/.proto";
    GOROOT = "$HOME/.go";
    GOBIN = "$HOME/.go/bin";
  };
  programs.zsh.initContent = lib.mkAfter ''
    (( $+commands[proto] )) && eval "$(proto activate zsh)"

    dotfiles-setup-dev() (
      set -e
      set -o pipefail
      if [[ ! -x "$PROTO_HOME/bin/proto" ]]; then
        local installer
        installer=$(mktemp)
        trap 'rm -f -- "$installer"' EXIT
        curl -fsSL https://moonrepo.dev/install/proto.sh -o "$installer"
        bash "$installer"
      fi
      "$PROTO_HOME/bin/proto" completions >| "$USER_ZSH_SITE_FUNCTIONS/_proto"
    )
  '';

  home.packages = with pkgs; [
    dprint
    imagemagick
    gh
    mkcert
    nss_latest
    nss_latest.tools
    nil
    # shortcut: nixd 2.9.4 lacks LLVM's filesystem argument, remove when nixpkgs fixes compatibility.
    (nixd.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace tools/nixd.cpp \
          --replace-fail '"NIXD_FLAGS"' 'nullptr, "NIXD_FLAGS"'
        substituteInPlace tools/nixd-attrset-eval.cpp \
          --replace-fail '"NIXD_NIXPKGS_EVAL_FLAGS"' 'nullptr, "NIXD_NIXPKGS_EVAL_FLAGS"'
      '';
    }))
    alejandra
    ffmpeg
    imagemagick
    monaspace
    ibm-plex
    source-code-pro
    jetbrains-mono
  ];
}
