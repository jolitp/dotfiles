{
  description = "Blender + Claude: create 3D scenes and animations by describing them";

  inputs = {
    # The official Blender add-on needs Blender 5.1+ (26.05 and 26.11 both have it).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Community repackaging of Anthropic's official .deb.
    # Deliberately not following our nixpkgs: it is built against nixpkgs-unstable.
    claude-desktop.url = "github:aaddrick/claude-desktop-debian";

    # Blender Lab's official MCP server. flake.lock pins the commit that gets run.
    blender-mcp-src = {
      url = "git+https://projects.blender.org/lab/blender_mcp.git";
      flake = false;
    };
  };

  outputs =
    { self, nixpkgs, claude-desktop, blender-mcp-src }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" "aarch64-linux" ];

      pkgsFor = lib.genAttrs systems (system: import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: lib.getName pkg == "claude-code";
      });

      # The MCP server. The source comes from flake.lock; uv downloads its
      # Python dependencies on first run.
      mkBlenderMcp = pkgs: blender: pkgs.writeShellApplication {
        name = "blender-mcp";
        runtimeInputs = [ pkgs.uv pkgs.coreutils ];
        text = ''
          # Use Nix's Python: the ones uv downloads don't run on NixOS.
          export UV_PYTHON=${lib.getExe pkgs.python313}
          export UV_PYTHON_DOWNLOADS=never
          # Prebuilt Python wheels expect these libraries.
          export LD_LIBRARY_PATH="${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
          export BLENDER_PATH="''${BLENDER_PATH:-${lib.getExe blender}}"

          # uv needs a writable project folder, so work from a copy of the pinned source.
          cache="''${XDG_CACHE_HOME:-$HOME/.cache}/claude-blender"
          project="$cache/${blender-mcp-src.rev}"
          if [ ! -d "$project" ]; then
            mkdir -p "$cache"
            tmp="$(mktemp -d "$cache/tmp.XXXXXX")"
            cp -R --no-preserve=mode ${blender-mcp-src}/. "$tmp"
            mv -T "$tmp" "$project"
          fi

          exec uv --directory "$project/mcp" run blender-mcp "$@"
        '';
      };

      # Claude Code with the Blender server already connected.
      mkClaudeBlender = pkgs: blender:
        let
          mcpConfig = pkgs.writeText "blender-mcp.json" (builtins.toJSON {
            mcpServers.blender = {
              type = "stdio";
              command = lib.getExe (mkBlenderMcp pkgs blender);
              args = [ ];
            };
          });
        in
        pkgs.writeShellApplication {
          name = "claude-blender";
          text = ''
            # The first start downloads the server, so allow more than the default wait.
            export MCP_TIMEOUT="''${MCP_TIMEOUT:-120000}"
            exec ${lib.getExe pkgs.claude-code} --mcp-config=${mcpConfig} "$@"
          '';
        };

      # One module body, for both NixOS and Home Manager.
      mkModule = installPath: { config, lib, pkgs, ... }:
        let
          cfg = config.programs.claude-blender;
          system = pkgs.stdenv.hostPlatform.system;
        in
        {
          options.programs.claude-blender = {
            enable = lib.mkEnableOption "Blender with Claude";
            blender = lib.mkOption {
              type = lib.types.package;
              default = pkgsFor.${system}.blender;
              defaultText = lib.literalMD "`blender` from this flake's nixpkgs";
              description = "Blender package to use (5.1 or newer).";
            };
            desktop.enable = lib.mkEnableOption "the Claude Desktop app" // { default = true; };
            cli.enable = lib.mkEnableOption "the claude-blender terminal command" // { default = true; };
          };

          config = lib.mkIf cfg.enable (lib.setAttrByPath installPath (
            [ cfg.blender ]
            ++ lib.optional cfg.desktop.enable claude-desktop.packages.${system}.claude-desktop-fhs
            ++ lib.optional cfg.cli.enable (mkClaudeBlender pkgsFor.${system} cfg.blender)
          ));
        };
    in
    {
      packages = lib.genAttrs systems (system:
        let pkgs = pkgsFor.${system}; in {
          default = self.packages.${system}.claude-blender;
          claude-blender = mkClaudeBlender pkgs pkgs.blender;
          blender-mcp = mkBlenderMcp pkgs pkgs.blender;
          claude-desktop = claude-desktop.packages.${system}.claude-desktop-fhs;
          inherit (pkgs) blender;
        });

      nixosModules.default = mkModule [ "environment" "systemPackages" ];
      homeModules.default = mkModule [ "home" "packages" ];
    };
}
