{ ... }:

{
  # Zed Editor Configuration
  # LLM Integration: Zed has built-in AI assistant support
  # Configure AI providers in Zed's settings or use OpenCode externally
  # Zed editor configuration matching Helix setup
  xdg.configFile."zed/settings.json" = {
    force = true;
    text = builtins.toJSON {
      # Theme
      theme = "One Dark";

      # Editor settings
      buffer_font_size = 14;
      ui_font_size = 14;
      relative_line_numbers = "enabled"; # enum since Zed 1.3x: enabled | disabled | wrapped
      show_edit_predictions = true;
      format_on_save = "on";
      autosave = "off";

      # Cursor settings
      cursor_blink = false;

      # Dev containers run on podman (modules/containers.nix). Zed looks up `podman` on PATH.
      # Classic builder: podman builds with buildah, not the docker buildx plugin.
      use_podman = true;
      dev_container_use_buildkit = false;

      # Terminal
      terminal = {
        font_size = 13;
        blinking = "off";
        shell = "system";
      };

      # Performance: Exclude large directories from file scanning to prevent memory bloat
      file_scan_exclusions = [
        # Dependencies
        "**/.git"
        "**/node_modules"
        "**/target"
        "**/vendor"
        "**/.venv"
        "**/venv"
        "**/env"
        "**/__pycache__"

        # Build artifacts
        "**/dist"
        "**/build"
        "**/.next"
        "**/.nuxt"
        "**/out"
        "**/.output"

        # Cache directories
        "**/.cache"
        "**/.pytest_cache"
        "**/.mypy_cache"
        "**/.ruff_cache"
        "**/.terraform"
        "**/.terragrunt-cache"
        "**/node_modules/.cache"
        "**/.go-build"

        # IDE and editor files
        "**/.idea"
        "**/.vscode"
        "**/.DS_Store"
        "**/*.swp"
        "**/*.swo"

        # Test coverage
        "**/coverage"
        "**/.coverage"
        "**/htmlcov"
        "**/.nyc_output"

        # Logs and temporary files
        "**/*.log"
        "**/logs"
        "**/tmp"
        "**/temp"
      ];

      # Language servers: Zed uses a binary found on PATH by default (lsp.<name>.binary.
      # ignore_system_version = false), so the Nix-installed servers need no per-server config.

      # ==============================================================================
      # LANGUAGE-SPECIFIC SETTINGS
      # Format on save, formatters, and LSP assignments
      # ==============================================================================
      languages = {
        # Go (Cloud-native development)
        Go = {
          tab_size = 4;
          hard_tabs = true;
          format_on_save = "on";
          formatter = {
            external = {
              command = "gofmt";
              arguments = [ ];
            };
          };
          language_servers = [ "gopls" ];
        };

        # Terraform (Infrastructure as Code)
        Terraform = {
          tab_size = 2;
          format_on_save = "on";
          formatter = {
            external = {
              command = "terraform";
              arguments = [
                "fmt"
                "-no-color"
                "-"
              ];
            };
          };
          language_servers = [ "terraform-ls" ];
        };

        # JSON (Config files, APIs)
        JSON = {
          tab_size = 2;
          format_on_save = "on";
          language_servers = [ "vscode-json-language-server" ];
        };

        # Bash/Shell Scripts (Zed's language name)
        "Shell Script" = {
          tab_size = 2;
          format_on_save = "on";
          formatter = {
            external = {
              command = "shfmt";
              arguments = [
                "-i"
                "2"
                "-bn"
                "-ci"
                "-sr"
              ];
            };
          };
          language_servers = [ "bash-language-server" ];
        };

        # Python (Scripting, tooling)
        Python = {
          tab_size = 4;
          format_on_save = "on";
          formatter = {
            external = {
              command = "black";
              arguments = [
                "--quiet"
                "-"
              ];
            };
          };
          language_servers = [ "pyright" ];
        };

        # Markdown (Documentation, runbooks, ADRs)
        Markdown = {
          tab_size = 2;
          format_on_save = "off"; # Preserve manual formatting
          language_servers = [ "marksman" ];
        };

        # Dockerfile (Container definitions)
        # Note: Zed has built-in Dockerfile support
        # Linting handled by hadolint (installed in security.nix)
        Dockerfile = {
          tab_size = 2;
          format_on_save = "off";
          language_servers = [ ];
        };

        # YAML (Kubernetes manifests, CI/CD configs)
        # Note: Zed automatically uses helm-ls when Chart.yaml is present
        YAML = {
          tab_size = 2;
          format_on_save = "on";
          language_servers = [ "yaml-language-server" "helm-ls" ];
        };

        # TOML (Config files)
        TOML = {
          tab_size = 2;
          format_on_save = "on";
          language_servers = [ "taplo" ];
        };

        # Nix / Home Manager
        Nix = {
          tab_size = 2;
          format_on_save = "on";
          formatter = {
            external = {
              command = "nixpkgs-fmt"; # matches the repo's CI check
              arguments = [ ];
            };
          };
          language_servers = [ "nil" ];
        };

        # Rust (System programming)
        Rust = {
          tab_size = 4;
          format_on_save = "on";
          # Default formatter (rust-analyzer) runs the project's rustup-managed rustfmt
          language_servers = [ "rust-analyzer" ];
        };

        # Rego (OPA / Conftest / Gatekeeper policies)
        Rego = {
          tab_size = 2;
          format_on_save = "on";
        };
      };
    };
  };
}
