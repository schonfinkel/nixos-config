{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  home = {
    username = "mbenevides";
    homeDirectory = "/home/mbenevides";
  };

  imports = [
    # Directories
    ../../home
  ];

  programs = {
    home-manager.enable = true;
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # Custom Home modules
  homeModules.commons = {
    enable = true;
  };

  homeModules.chats = {
    enable = true;
  };

  homeModules.emacs = {
    enable = true;
  };

  homeModules.firefox = {
    enable = true;
  };

  homeModules.hyprland = {
    enable = true;
    monitors = [
      "HDMI-A-1,highres,0x0,2"
      "eDP-1,highres,1920x0,1"
    ];
    # Keyboard layout is inherited from services.xserver.xkb in ./configuration.nix.
  };

  homeModules.noctalia = {
    enable = true;
    timeZone = "America/Sao_Paulo";
  };

  homeModules.ghostty = {
    enable = true;
  };

  # AI coding agents (llm-agents.nix) + declarative MCP servers.
  homeModules.llms = {
    enable = true;

    # Work MCPs: loaded by cursor/opencode and by `ccp` under the work profile.
    # Both use OAuth: authenticate once per client (`cursor-agent mcp login`,
    # `opencode mcp auth`, `/mcp`). Jenkins stays off this machine.
    mcpServers = {
      atlassian.url = "https://mcp.atlassian.com/v2/mcp";
      datadog.url = "https://mcp.datadoghq.com/v1/mcp?toolsets=core";
    };

    # Secret-free servers available on every profile and host.
    personalMcpServers = {
      nixos.command = "${
        inputs.mcp-nixos.packages.${pkgs.stdenv.hostPlatform.system}.mcp-nixos
      }/bin/mcp-nixos";
    };
  };

  homeModules.media = {
    enable = true;
  };

  homeModules.neovim = {
    enable = true;
  };

  homeModules.programming = {
    enable = true;
    enableWorkProfile = true;
  };

  homeModules.security = {
    enable = true;
    gpg = {
      enable = true;
      sshKeys = [
        "23C94318A1D57DA26574677539EC504CB2A49981"
        "66B671191FC245EC5A814702D4EFEF49D4E53C9E"
      ];
    };
  };

  homeModules.themes = {
    enable = true;
  };

  homeModules.zshell = {
    enable = true;
  };

  homeModules.vscode = {
    enable = true;
  };
}
