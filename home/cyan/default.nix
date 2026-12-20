{ config, inputs, pkgs, lib, ... }:
{
  imports = [
    ../claude
    ../ghostty.nix
    ../git.nix
    ../herdr
    ../kitty.nix
    ../lang
    # ../lang/dotnet.nix
    ../lang/elixir.nix
    ../lang/yaml.nix
    ../neovim
    # ../opencode
    ../sally.nix
    ../shell.nix
    ../sidecar
    ../tmux
  ];

  home.packages = with pkgs; [
    agent-browser
    amp-cli
    asdf-vm
    bun
    chafa
    docker-compose
    exercism
    ffmpeg
    gitleaks
    go
    go-task
    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.kubectl google-cloud-sdk.components.gke-gcloud-auth-plugin google-cloud-sdk.components.bq ])
    graphite-cli
    kubernetes-helm
    lefthook
    node-gyp
    slack
    slidev-cli
    tesseract
    uv
    yarn
    yt-dlp
  ];

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "24.11";


  # Let home Manager install and manage itself.
  programs.home-manager.enable = true;

  # mise owns elixir/erlang here; see home/lang/elixir.nix
  lang.elixir.useNixToolchain = false;

  # k9s
  programs.k9s.enable = true;

  programs.vscode.enable = true;

  home = {
    sessionVariables = {
      CC = "${pkgs.llvmPackages_20.libcxxClang}/bin/clang";
      CXX = "${pkgs.llvmPackages_20.libcxxClang}/bin/clang++";
      DOTNET_ROOT = "/usr/local/share/dotnet";
    };
    sessionPath = [
      "$HOME/.bun/bin"
      "/opt/local/bin" 
      "/opt/local/sbin" 
      "$HOME/.npm-packages/bin" 
      "$HOME/.opencode/bin" 
      "$HOME/.dotnet/tools"
      "/usr/local/share/dotnet"
      "$HOME/.local/bin"
      "/opt/homebrew/opt/python@3.14/libexec/bin"
    ];
    file.".npmrc".source = ../npm/.npmrc;
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        HostName = "github.com";
        IdentityFile = "/Users/jasonnoonan/.ssh/id_ed25519";
        AddKeysToAgent = "yes";
      };
    };
  };

  programs.zsh.shellAliases = {
    handshake = "export NIXPKGS_ALLOW_BROKEN=1 && export NIXPKGS_ALLOW_INSECURE=1 && sudo /run/current-system/sw/bin/darwin-rebuild switch --flake /Users/jasonnoonan/.config/nix-darwin --impure";
  };
}
