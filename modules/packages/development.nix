{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    # Development tools and editors
    helix
    zed-editor
    git
    pre-commit
    devbox
    just
    go-task
    devcontainer # Dev Containers CLI; drives podman via the `docker` shim
    python3
    cobra-cli
    lazygit
    jless
    direnv
    buildkit
    buildkite-cli

    # Go development ecosystem
    go
    golangci-lint
    gotools
    goreleaser
    upx
    entr

    # Language servers and formatters
    # Kubernetes / Helm
    helm-ls
    yaml-language-server

    # Terraform / AWS infra
    terraform-ls

    # Core languages
    bash-language-server
    pyright
    (lib.hiPrio gopls) # gopls 0.21+ and gotools both ship `modernize`; prefer gopls's copy
    rust-analyzer

    # Data / configs
    taplo
    nil
    vscode-langservers-extracted # Provides JSON, HTML, CSS, ESLint LSPs

    # Docs & system
    marksman
    systemd-language-server

    # Formatters
    shfmt # Shell/Bash formatter
    black # Python formatter
    nixpkgs-fmt # Nix formatter (house style; CI runs nixpkgs-fmt --check)

    # Linters / diagnostics
    tflint
    shellcheck
    yamllint

    # Development and testing tools
    k6
    sonobuoy
    postman
    newman
    mdr
    # Disabled: depends on python-jose 3.5.0, marked insecure (CVE-2026-120459).
    # Re-enable once nixpkgs ships a fixed python-jose.
    # localstack
    # jetbrains.goland
  ];
}
