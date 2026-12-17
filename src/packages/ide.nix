# src/packages/ide.nix
# IDE and developer experience tools
#
# Includes:
#   - TUI tools (lazygit, htop, btop, etc.)
#   - AI coding agents (opencode)
#   - HTTP request files (hurl; Helix highlights and formats .hurl)
#   - Cloudflare developer platform CLI tools
#   - LSP servers for Claude Code CLI code intelligence

{ pkgs }:

{
  packages = with pkgs; [
    lazygit # Git TUI
    htop # Process monitor
    # btop → wrapped with Catppuccin theme in cli.nix (config.btop.package)
    # bottom → provided in cli.nix (in packages.default)
    macchina # System info fetcher
    bat # cat with syntax highlighting
    eza # Modern ls
    dust # Disk usage analyzer
    # tree → wrapped in src/config/ (in packages.default via cli.nix)

    # HTTP requests as plain-text files, run from the shell (hurl) and
    # edited in Helix (bundled hurl grammar, hurlfmt formatter)
    hurl

    # Tree-sitter CLI: grammar development and query testing
    tree-sitter

    # Document and image tooling (terminal image previews, PDF and LaTeX
    # rendering, Mermaid diagrams to SVG/PNG)
    imagemagick # Image conversion (magick/convert)
    ghostscript # PDF rendering (gs)
    tectonic # LaTeX rendering
    mermaid-cli # Mermaid diagram rendering (mmdc)

    # Cloudflare developer platform CLI tools
    # wrangler # CLI for Cloudflare Workers, Pages, KV, R2, D1, Workflows (122K files in node_modules — re-enable when needed)
    cloudflared # Cloudflare Tunnel, Access, DNS over HTTPS
    flarectl # CLI for interacting with Cloudflare account

    # Documentation site generation
    hugo # Static site generator for docs (Go-based, works with Docsy theme)

    # Language Server Protocol (LSP) servers for Claude Code CLI code intelligence
    # https://docs.anthropic.com/en/docs/claude-code/settings#code-intelligence
    # gopls → provided in goPackages (languages.nix)
    lua-language-server # Lua LSP server
    # pyright → pythonEnv (pulumi.nix pyrightPkg) + config/linters/pyright/ wrapper
    # rust-analyzer → provided as extension in rustPackages (languages.nix)
    # typescript-language-server → provided in nodejsPackages (languages.nix)
    nil # Nix LSP server

    # Git forge CLI tools (used as git credential helpers)
    # gh, tea, forgejo-cli → provided in cli.nix (in packages.default)
    # Note: forgejo-cli is provided by programs.forgejo.cliPackages

    # Model Context Protocol (MCP) servers for Claude Code
    github-mcp-server # GitHub issues, PRs, code search
    gitea-mcp-server # Forgejo/Gitea integration
    mcp-k8s-go # Kubernetes cluster interaction

    # Nix flake development tools
    flake-checker # Health checks for Nix flakes
    nvd # Nix package version diff tool
    # nixfmt → src/config/formatters/nixfmt.nix (in packages.default)
  ];

  shellHook = "";
  env = { };
}
