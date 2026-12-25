{
  config,
  pkgs,
  lib,
  ...
}:

{
  home.packages = with pkgs; [
    # General AI CLI
    gemini-cli-bin
    chatgpt-cli
    aider-chat

    # Code AI CLI
    claude-code
    codex
    opencode
    ollama
    # open-webui

    # Spec-Driven Development (github/spec-kit) — provides `specify`
    spec-kit

  ];

  # Blender + Claude Desktop + `claude-blender` (Claude Code wired to Blender's MCP server)
  # flake: ./claude-blender/flake.nix
  programs.claude-blender = {
    enable = true;
    blender = pkgs.blender; # same Blender as home/packages.nix
  };
}
