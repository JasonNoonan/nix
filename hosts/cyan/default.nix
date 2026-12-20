{ pkgs, self, ... }:
{
  environment.systemPackages = [ pkgs.vim ];

  # Allow specific unfree packages without needing NIXPKGS_ALLOW_UNFREE / --impure.
  # home-manager uses global pkgs, so this covers home.packages too.
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (pkgs.lib.getName pkg) [ "amp-cli" ];

  nix.settings.experimental-features = "nix-command flakes";

  # Enable nix flakes
  nix.package = pkgs.nixVersions.stable;
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  system.primaryUser = "jasonnoonan";

  programs.zsh.enable = true;

  # NOTE: Touch ID for sudo (security.pam.services.sudo_local) is disabled on
  # this host. CyberArk EPM rewrites /etc/pam.d/sudo and inserts its own
  # `auth sufficient` module *above* the `include sudo_local` line, so it
  # intercepts sudo and pops its own password dialog before pam_tid is ever
  # reached — Touch ID never gets offered. Re-add the block below if PDQ IT
  # approves / reconfigures CyberArk to fall through to Touch ID:
  #   security.pam.services.sudo_local = {
  #     touchIdAuth = true;
  #     reattach = true;
  #   };

  # TODO(nix-darwin#1819): drop both lines once that PR merges, then
  # `nix flake update nix-darwin`. Tracking issue: nix-darwin#1817.
  # nix-darwin's HTML manual builder calls `nixos-render-docs ... --toc-depth`,
  # a flag removed in current nixpkgs-unstable, so darwin-manual-html fails to
  # build. Two independent things pull it into the closure:
  #  1) this system's own docs — skip the HTML manual + darwin-help (man/info
  #     pages stay enabled),
  #  2) darwin-uninstaller, which bundles a *default-config* reference system
  #     (docs on) we can't reach from here — so drop the uninstaller tool too.
  documentation.doc.enable = false;
  system.tools.darwin-uninstaller.enable = false;

  nixpkgs = {
    overlays = [ (import ../../overlays/asdf-vm.nix) ];

    config = {
      allowUnfree = true;
      allowUnsupportedSystems = true;
    };

    hostPlatform = "aarch64-darwin";
  };

  users.users.jasonnoonan.home = "/Users/jasonnoonan";

  homebrew = {
    enable = true;
    onActivation =
      {
        autoUpdate = true;
        cleanup = "zap";
        upgrade = true;
      };

    taps = [
      "homebrew/cask"
      "marcus/tap"
      { name = "anomalyco/tap"; trusted = true; }
      { name = "ampcode/tap"; trusted = true; }
    ];

    brews = [
      # mise from homebrew: nixpkgs lags releases; upgraded on each rebuild
      "mise"
      "python@3.14"
      "python-tk@3.14"
      "qemu"
      "td"
    ];

    casks = [
      "1password"
      "amethyst"
      { name = "ampcode/tap/amp@beta"; greedy = true; }
      { name = "claude-code@latest"; greedy = true; }
      "discord"
      "docker-desktop"
      # "dotnet-sdk@8"
      "firefox"
      "geekbench"
      "ghostty"
      "google-chrome"
      "hex"
      "keeper-password-manager"
      "libreoffice"
      "notion"
      "obs"
      "postman"
      "spotify"
      "supacode"
    ];
  };

  networking.hostName = "cyan";

  system = {
    defaults = {
      dock.appswitcher-all-displays = true;
      dock.autohide = true;
      dock.showhidden = true;

      trackpad.Clicking = true;
      trackpad.TrackpadThreeFingerDrag = false;
      finder.ShowPathbar = true;
      finder.ShowStatusBar = true;
      loginwindow.GuestEnabled = false;
      loginwindow.autoLoginUser = "jasonnoonan";
      NSGlobalDomain.NSAutomaticSpellingCorrectionEnabled = false;
    };

    configurationRevision = self.rev or self.dirtyRev or null;

    stateVersion = 4;
  };
}
