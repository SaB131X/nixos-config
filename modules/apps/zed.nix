# modules/apps/zed.nix
{ config, pkgs, lib, ... }:

{
  options.apps.zed = {
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      # Some examples
      example = [ "sab131x" "alice" ];
      description = "List of users, which will get Zed editor instance from Home Manager";
    };
  };
  config = lib.mkIf (config.apps.zed.users != []) {
    environment.systemPackages = with pkgs; [
      # .NET SDK
      dotnet-sdk_10

      # LSP
      nixd            # Nix
      roslyn-ls       # C#
      fsautocomplete  # F#
      rust-analyzer   # Rust
      pyright         # Python

      # Additions
      # NodeJS may be required for some extensions
      nodejs
    ];

    home-manager.users = lib.genAttrs config.apps.zed.users (username: { ... }: {
      home.sessionVariables = {
        DOTNET_ROOT = "${pkgs.dotnet-sdk_10}/share/dotnet";
      };
      programs.zed-editor = {
        enable = true;
        userSettings = {
          languages = { 
            Nix = {
              "language_servers" = ["nixd" "!nil"];
            };
            CSharp = {
              "language_servers" = ["!csharp-ls" "roslyn" "!omnisharp"];
            };
            FSharp = {
              "language_servers" = ["fsautocomplete"];
            };
            Rust = {
              "language_servers" = ["rust-analyzer"];
            };
            Python = {
              "language_servers" = ["pyright" "!pylsp" "!basedpyright"];
            };
          };
          lsp = {
            roslyn = {
              binary = {
                path = "${pkgs.roslyn-ls}/bin/Microsoft.CodeAnalysis.LanguageServer";
                arguments = [ "--stdio" "--autoLoadProjects" ];
              };
            };
            fsautocomplete = {
              binary = {
                path = "${pkgs.fsautocomplete}/bin/fsautocomplete";
              };
            };
            nixd = {
              binary = {
                path = "${pkgs.nixd}/bin/nixd";
              };
            };
            rust-analyzer = {
              binary = {
                path = "${pkgs.rust-analyzer}/bin/rust-analyzer";
              };
            };
            pyright = {
              binary = {
                path = "${pkgs.pyright}/bin/pyright-langserver";
              };
            };
          };
          vim_mode = false;
          disable_ai = true;
          node.auto_install = false;
          telemetry = {
            diagnostics = false;
            metrics = false;
          };
        };
      };
    });
  };
}