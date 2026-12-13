{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.profiles.development;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.profiles.development.enable = mkEnableOption "Developer environment packages and tools";
  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs.unstable; [
      # Core utilities
      git
      gnupg
      wget
      curl
      direnv
      nix-direnv
      sops
      age
      gettext

      # Shell & terminal
      bash
      zsh-completions
      tmux
      starship

      # Editors & IDEs
      neovim
      vscode
      zed-editor
      heynote

      # AI tools
      codex
      claude-code

      # Build tools & compilers
      gcc
      gnumake
      pkg-config
      cmake
      just
      go-task
      protobuf_33
      buf
      tree-sitter # required by nvim-treesitter `main`

      # API client
      yaak

      # Go
      go
      gopls
      delve
      golangci-lint
      gotools # goimports

      # Python
      python3

      # JavaScript/TypeScript
      nodejs
      bun
      prettierd
      vite

      # Rust
      rustc
      cargo
      rust-analyzer
      rustup

      # Zig
      zig
      zls

      # Lua
      lua-language-server
      stylua

      # Nix
      nixd
      nixfmt

      # Container tools
      lazydocker
      devpod
      cosign

      # Kubernetes tools
      clusterctl
      kubebuilder
      kubectl
      kubectx
      kubecolor
      kubectl-cnpg
      kubectl-df-pv
      krew
      k9s
      kind
      kubernetes-helm
      fluxcd

      # Platform tools
      inputs.vshn-flakes.packages.${pkgs.stdenv.hostPlatform.system}.commodore
      openshift
      talosctl
      omnictl
      exoscale-cli
      hcloud
      openstack-rs
      vault

      # Infrastructure as Code
      packer
      opentofu

      # Git tools
      lazygit
      gitleaks
      pre-commit
      conform
      gh

      # SSH/Security
      keychain

      # Virtualization
      virt-manager
      qemu

      # Databases
      postgresql
    ];

    # gpg needs an agent with a pinentry to create and use keys
    programs.gnupg = {
      package = pkgs.unstable.gnupg;
      agent = {
        enable = true;
        pinentryPackage = pkgs.unstable.pinentry-qt;
      };
    };

    # Enable fonts for development
    fonts.packages = with pkgs.unstable; [
      nerd-fonts.blex-mono
    ];

    networking.nftables.enable = true;
    networking.firewall.trustedInterfaces = [
      "docker0"
      "br-+"
    ];

    # Enable virtualization
    virtualisation = {
      docker = {
        enable = true;
        daemon.settings = {
          dns = [
            "1.1.1.1"
            "8.8.8.8"
          ];
          firewall-backend = "nftables";
        };
      };
      libvirtd.enable = true;
    };

    # Docker's nftables backend shells out to `nft`; service PATH is restricted.
    systemd.services.docker.path = [ pkgs.nftables ];

    # Add user to libvirtd and docker groups
    users.users.marco.extraGroups = [
      "libvirtd"
      "docker"
    ];
  };
}
