{
  description = "Probwebdev Darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs @ {
    self,
    nix-darwin,
    nix-homebrew,
    home-manager,
    nixpkgs,
  }: let
    username = "rharbul";
    configuration = {pkgs, ...}: {
      # List packages installed in system profile. To search by name, run:
      # $ nix-env -qaP | grep wget
      environment.systemPackages = with pkgs; [
      ];

      homebrew = {
        enable = true;
        taps = [
          "azure/functions"
          "azure/kubelogin"
          "hashicorp/tap"
          "anomalyco/tap"
          "stablyai/orca"
        ];
        brews = [
          "xz"
          { name = "libpq"; link = true; }
          "pinentry-mac"
          "kubernetes-cli"
          "k9s"
          "azure-functions-core-tools@4"
          "azure/kubelogin/kubelogin"
          "hashicorp/tap/terraform"
          "anomalyco/tap/opencode-v2"
        ];
        casks = [
          "affinity"
          "figma"
          "ghostty"
          "bruno"
          "claude"
          "claude-code@latest"
          "chatgpt"
          "codex"
          "copilot-cli"
          "rex-app"
          "herdr-app"
          "stablyai/orca/orca"
          "docker-desktop"
          "devtoys"
          "1password"
          "bitwarden"
          "jetbrains-toolbox"
          "google-chrome"
          "firefox"
          "discord"
          "telegram"
          "spotify"
          "libreoffice"
          "visual-studio-code"
          "zed"
          "dotnet-sdk"
          "azure-cli"
          "microsoft-auto-update"
          "microsoft-outlook"
          "microsoft-teams"
        ];
        onActivation.cleanup = "zap";
      };

      # MacOS defaults
      system.primaryUser = "${username}";
      system.defaults = {
        # requires logout to take effect
        trackpad.Clicking = true;
        # dock settings
        dock.minimize-to-application = true;
        dock.show-recents = false;
        dock.scroll-to-open = true;
      };

      # Create /etc/zshrc that loads the nix-darwin environment.
      programs.zsh.enable = true; # default shell on catalina
      programs.zsh.enableCompletion = false;
      programs.zsh.enableBashCompletion = false;

      # Set Git commit hash for darwin-version.
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 6;

      # Disable nix management by nix-darwin as Determinate Nix is used
      nix.enable = false;

      launchd.daemons.nix-store-gc.serviceConfig = {
        UserName = "root";
        ProgramArguments = [
          "/nix/var/nix/profiles/default/bin/nix-collect-garbage"
          "-d"
        ];
        StartCalendarInterval = { Weekday = 7; Hour = 3; Minute = 15; };
      };

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";
      nixpkgs.config.allowUnfree = true;

      nix-homebrew = {
        enable = true;
        enableRosetta = true;
        user = "${username}";
        trust = {
          taps = [
            "azure/functions"
            "azure/kubelogin"
            "hashicorp/tap"
            "anomalyco/tap"
            "stablyai/orca"
          ];
        };
      };

      home-manager = {
        useGlobalPkgs = false;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = {
          inherit username;
        };
        users."${username}" = import ./home-mbp14.nix;
      };

      users.users.${username}.home = "/Users/${username}";
    };
  in {
    # Build darwin flake using:
    # $ darwin-rebuild switch --flake ~/.dotfiles/nix/darwin#mbp
    darwinConfigurations."mbp" = nix-darwin.lib.darwinSystem {
      modules = [
        nix-homebrew.darwinModules.nix-homebrew
        home-manager.darwinModules.home-manager
        configuration
      ];
    };

    # Expose the package set, including overlays, for convenience.
    darwinPackages = self.darwinConfigurations."mbp".pkgs;
  };
}
