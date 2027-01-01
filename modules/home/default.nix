# modules/home/default.nix
{ config, pkgs, lib, ... }:

{
  # Standard home manager settings,
  # they tell it which user is using it and where to install stuff
  home = {
    username = "sab131x";
    homeDirectory = "/home/sab131x";
    # this setting removes the warning if your home manager
    # is newer or older than the rest of the system
    enableNixpkgsReleaseCheck = false;
  };
  # List of software to install in home directory
  programs = {
    # Settings of the git itself
    git = {
      enable = true;
      settings = {
        # Set your user
        user = {
          name = "SaB131X";
          email = "sea1024wm@gmail.com";
        };
        # Set repo init parameters
        init = {
          # in older versions git defaults to 'master' which is
          # an unfortunate reference to either a power play or
          # to ownership over someone, you decide, i js prefer 'main'
          defaultBranch = "main";
        };
      };
    };
    # gh (github cli) used to auth into github
    gh = {
      enable = true;
      # don't set up any custom settings for it on first login
      # since it'll create readonly config where it won't be able
      # to write your encrypted key, so login first then customize.
    };
    # yazi is just a cool file manager
    yazi = {
      enable = true;
      plugins = with pkgs.yaziPlugins; {
        git.package = git;
      };
    };
    btop.enable = true;
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion = {
        enable = true;
      };
      fastSyntaxHighlighting = {
        enable = true;
        theme = "default";
      };
      oh-my-zsh = {
        enable = true;
      };
    };
    atuin = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        auto_sync = true;
        sync_frequency = "15m";
        search_mode = "fuzzy";
      };
    };
    # starship is used to make your system prompt look fancy
    starship = {
      enable = true;
      enableZshIntegration = true;
      # here i try to mimic nixos defaults for bash
      settings = {
        format = "$nix_shell \\[$username@$hostname:$directory\\] $git_branch$git_status";
        add_newline = false;
        nix_shell = {
          format = "[$symbol]($style)";
          symbol = "\\[nix-shell\\]";
          style = "bold bold";
        };
        username = {
          style_user = "bold bold";
          show_always = true;
          format = "$user";
        };
        hostname = {
          style = "bold bold";
          ssh_only = false;
          format = "$hostname";
        };
        directory = {
          style = "bold bold";
          format = "$path";
          truncation_length = 0;
          truncate_to_repo = true;
        };
        git_branch = {
          format = "[$branch]($style) ";
          style = "bold purple";
        };
        git_status = {
          format = "[$all_status$ahead_behind]($style) ";
          style = "bold red";
        };
      };
    };
    ghostty = {
      enable = true;
      enableZshIntegration = true;
      systemd.enable = true;
      settings = {
        background-opacity = lib.mkDefault 0.73;
        # shell-integration-features = "ssh-env,ssh-terminfo";
      };
    };
  };
  home.stateVersion = "26.05";
}
