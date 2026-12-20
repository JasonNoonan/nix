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

  nixpkgs = {
    overlays = [ (import ../../overlays/asdf-vm.nix) ];

    config = {
      allowUnfree = true;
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
      "python@3.14"
      "python-tk@3.14"
      "td"
    ];

    casks = [
      "1password"
      "amethyst"
      { name = "ampcode/tap/amp@beta"; greedy = true; }
      { name = "claude-code@latest"; greedy = true; }
      "docker-desktop"
      # "dotnet-sdk@8"
      "firefox"
      "geekbench"
      "ghostty"
      "hex"
      "inkscape"
      "keeper-password-manager"
      "libreoffice"
      "notion"
      "obs"
      "postman"
      "raycast"
      "supacode"
      "spotify"
    ];
  };

  networking.hostName = "leo";

  launchd.user.agents.docker = {
    serviceConfig = {
      ProgramArguments = [ "/usr/bin/open" "-ga" "/Applications/Docker.app" ];
      RunAtLoad = true;
      KeepAlive = false;
    };
  };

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

    stateVersion = 5;
  };
}
