# src/programs/helix/languages.nix
# Konductor language configuration. default.nix compiles this file into
# Helix's built-in defaults, where merge_toml_values merges it over upstream
# languages.toml at depth 3. Helix then merges the user's
# ~/.config/helix/languages.toml and a trusted workspace's
# .helix/languages.toml over the defaults.
#
# A [[language]] entry merges into the upstream entry of the same name, and
# each key it sets replaces the upstream value. Tables below that depth, such
# as a server's config or a language's debugger, replace the upstream table
# whole.
#
# Formatter ownership follows src/config/formatters/treefmt.nix with one
# formatter per file type. Every formatter and server is the store-pinned
# binary that nix fmt, lefthook and CI run. Helix pipes the buffer to each
# formatter, and %{buffer_name} gives path-scoped tools the real file name for
# EditorConfig, ignore files and plugin selection.

{
  pkgs,
  lib,
  config,
  languages,
}:

let
  inherit (config) formatters linters;
  exe = lib.getExe;

  snippets = import ./snippets.nix { inherit pkgs; };

  # Formatter commands follow treefmt.nix ownership.
  fmt = {
    nixfmt = {
      command = exe formatters.nixfmt.package;
    };
    ruff = {
      command = exe linters.ruff.package;
      args = [
        "format"
        "--stdin-filename"
        "%{buffer_name}"
        "-"
      ];
    };
    biome = {
      command = exe formatters.biome.package;
      args = [
        "format"
        "--stdin-file-path=%{buffer_name}"
      ];
    };
    prettier = {
      command = exe formatters.prettier.package;
      args = [
        "--stdin-filepath"
        "%{buffer_name}"
      ];
    };
    shfmt = {
      command = exe formatters.shfmt.package;
      args = [
        "--filename"
        "%{buffer_name}"
      ];
    };
    taplo = {
      command = exe formatters.taplo.package;
      args = [
        "format"
        "--stdin-filepath"
        "%{buffer_name}"
        "-"
      ];
    };
    gofumpt = {
      command = exe pkgs.gofumpt;
    };
    stylua = {
      command = exe pkgs.stylua;
      args = [
        "--stdin-filepath"
        "%{buffer_name}"
        "-"
      ];
    };
    rustfmt = {
      command = lib.getExe' languages.rustToolchain "rustfmt";
      args = [
        "--edition"
        "2024"
      ];
    };
  };

  # formatted builds a language entry that runs formatter on save.
  formatted =
    name: formatter: extra:
    {
      inherit name formatter;
      auto-format = true;
    }
    // extra;
in
{
  language-server = {
    nil = {
      command = exe pkgs.nil;
      # nil formats with the same nixfmt that treefmt runs.
      config.nil.formatting.command = [ (exe formatters.nixfmt.package) ];
    };
    # Ruff's server provides lint diagnostics and the organize-imports code
    # action. The ruff formatter entry formats after the code action sorts
    # imports, in the order treefmt runs them.
    ruff = {
      command = exe linters.ruff.package;
      args = [ "server" ];
    };
    # pyright-langserver resolves imports from the Nix python.withPackages
    # interpreter that the pyright CLI wrapper passes as --pythonpath.
    pyright = {
      command = lib.getExe' linters.pyright.unwrapped "pyright-langserver";
      args = [ "--stdio" ];
      config.python.pythonPath = "${languages.pythonEnv}/bin/python3";
    };
    # The merge replaces a server's config table whole. Each config here
    # restates upstream's settings beside Konductor's.
    gopls = {
      command = exe pkgs.gopls;
      config = {
        gofumpt = true;
        staticcheck = true;
        # Upstream [language-server.gopls.config.hints] values.
        hints = {
          assignVariableTypes = true;
          compositeLiteralFields = true;
          constantValues = true;
          functionTypeParameters = true;
          parameterNames = true;
          rangeVariableTypes = true;
        };
      };
    };
    # golangci-lint-langserver runs the wrapped linter with upstream's command
    # list, so live diagnostics apply the repository's .golangci.yml as CI does.
    golangci-lint-lsp = {
      command = exe pkgs.golangci-lint-langserver;
      config.command = [
        (exe linters.golangci-lint.package)
        "run"
        "--output.json.path=stdout"
        "--show-stats=false"
        "--issues-exit-code=1"
      ];
    };
    # Clippy owns idiom checks under BeautifulRust §1. On-save diagnostics run
    # clippy and honour the crate's [lints] table and clippy.toml.
    rust-analyzer = {
      command = lib.getExe' languages.rustToolchain "rust-analyzer";
      config = {
        check.command = "clippy";
        # Upstream [language-server.rust-analyzer.config] values.
        inlayHints = {
          bindingModeHints.enable = false;
          closingBraceHints.minLines = 10;
          closureReturnTypeHints.enable = "with_block";
          discriminantHints.enable = "fieldless";
          lifetimeElisionHints.enable = "skip_trivial";
          typeHints.hideClosureInitialization = false;
        };
        files.watcher = "server";
      };
    };
    # nixd completes Nix options and packages beside nil, as upstream pairs them.
    nixd.command = exe pkgs.nixd;
    # actions-languageserver checks workflow schema and expressions, and
    # zizmor audits workflow security.
    actions-language-server.command = exe pkgs.actions-languageserver;
    zizmor = {
      command = exe pkgs.zizmor;
      args = [ "--lsp" ];
    };
    docker-compose-langserver.command = exe pkgs.docker-compose-language-service;
    docker-language-server.command = exe pkgs.docker-language-server;
    ansible-language-server.command = exe pkgs.ansible-language-server;
    systemd-lsp.command = exe pkgs.systemd-lsp;
    # ts_query_ls checks tree-sitter query files such as runtime/queries.
    ts_query_ls.command = exe pkgs.ts_query_ls;
    # tombi validates TOML against known schemas beside taplo. The taplo
    # formatter entry keeps formatting.
    tombi.command = exe pkgs.tombi;
    typescript-language-server.command = exe pkgs.typescript-language-server;
    bash-language-server.command = exe pkgs.bash-language-server;
    yaml-language-server.command = exe pkgs.yaml-language-server;
    vscode-json-language-server.command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-json-language-server";
    vscode-css-language-server.command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-css-language-server";
    vscode-html-language-server.command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-html-language-server";
    docker-langserver.command = exe pkgs.dockerfile-language-server;
    taplo = {
      command = exe formatters.taplo.package;
      args = [
        "lsp"
        "stdio"
      ];
    };
    lua-language-server.command = exe pkgs.lua-language-server;
    # scls serves the friendly-snippets collection. Helix's own completion
    # keeps words and paths. The environment reaches only this server.
    scls = {
      command = exe pkgs.simple-completion-language-server;
      config = {
        feature_snippets = true;
        feature_words = false;
        feature_paths = false;
        snippets_first = false;
      };
      environment = {
        EXTERNAL_SNIPPETS_CONFIG = "${snippets}/${snippets.configFile}";
        SNIPPETS_PATH = "${snippets}/user";
      };
    };
    # mpls serves a live Markdown preview on 127.0.0.1. space m opens it with
    # :lsp-workspace-command open-preview. The preview uses the editor's
    # Catppuccin Frappé theme, and --full-sync keeps it exact through :reflow.
    mpls = {
      command = exe pkgs.mpls;
      args = [
        "--no-auto"
        "--full-sync"
        "--theme"
        "catppuccin-frappe"
        "--enable-emoji"
        "--enable-footnotes"
      ];
    };
    # harper-ls reports spelling and grammar in prose.
    harper-ls = {
      command = exe pkgs.harper;
      args = [ "--stdio" ];
    };
    # steel-language-server serves Steel, the Scheme of init.scm and plugins.
    steel-language-server.command = lib.getExe' pkgs.steel "steel-language-server";
  }
  # marksman requires .NET, and .NET on Darwin pulls an uncached LLVM build.
  // lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isDarwin) {
    marksman.command = exe pkgs.marksman;
  };

  # scls joins every Konductor language. hurl sets no other servers and has
  # none upstream.
  language =
    map (entry: entry // { language-servers = (entry.language-servers or [ ]) ++ [ "scls" ]; })
      [
        (formatted "nix" fmt.nixfmt {
          language-servers = [
            "nil"
            "nixd"
          ];
        })
        (formatted "python" fmt.ruff {
          language-servers = [
            "pyright"
            "ruff"
          ];
          code-actions-on-save = [ "source.organizeImports.ruff" ];
        })
        (formatted "go" fmt.gofumpt {
          language-servers = [
            "gopls"
            "golangci-lint-lsp"
          ];
          code-actions-on-save = [ "source.organizeImports" ];
        })
        (formatted "rust" fmt.rustfmt { language-servers = [ "rust-analyzer" ]; })
        (formatted "javascript" fmt.biome { language-servers = [ "typescript-language-server" ]; })
        (formatted "jsx" fmt.biome { language-servers = [ "typescript-language-server" ]; })
        (formatted "typescript" fmt.biome { language-servers = [ "typescript-language-server" ]; })
        (formatted "tsx" fmt.biome { language-servers = [ "typescript-language-server" ]; })
        (formatted "json" fmt.biome { language-servers = [ "vscode-json-language-server" ]; })
        (formatted "jsonc" fmt.biome { language-servers = [ "vscode-json-language-server" ]; })
        (formatted "yaml" fmt.prettier {
          language-servers = [
            "yaml-language-server"
            "ansible-language-server"
          ];
        })
        # Prettier formats workflow and compose YAML, as treefmt assigns YAML.
        (formatted "github-action" fmt.prettier {
          language-servers = [
            "actions-language-server"
            "yaml-language-server"
            "zizmor"
          ];
        })
        (formatted "docker-compose" fmt.prettier {
          language-servers = [
            "docker-compose-langserver"
            "yaml-language-server"
            "docker-language-server"
          ];
        })
        # mpls renders a live browser preview with KaTeX math, Mermaid and GitHub
        # alerts. marksman resolves links, references and the table of contents.
        (formatted "markdown" fmt.prettier {
          language-servers = lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [ "marksman" ] ++ [
            "mpls"
            "harper-ls"
          ];
          soft-wrap.enable = true;
        })
        {
          name = "git-commit";
          language-servers = [ "harper-ls" ];
          soft-wrap.enable = true;
        }
        (formatted "html" fmt.prettier { language-servers = [ "vscode-html-language-server" ]; })
        (formatted "css" fmt.prettier { language-servers = [ "vscode-css-language-server" ]; })
        (formatted "scss" fmt.prettier { language-servers = [ "vscode-css-language-server" ]; })
        (formatted "astro" fmt.prettier { language-servers = [ ]; })
        (formatted "bash" fmt.shfmt { language-servers = [ "bash-language-server" ]; })
        (formatted "toml" fmt.taplo {
          language-servers = [
            "taplo"
            "tombi"
          ];
        })
        (formatted "miseconfig" fmt.taplo {
          language-servers = [
            "taplo"
            "tombi"
          ];
        })
        # mise task files from task_config.includes declare each task as a
        # top-level table, outside the [tasks] table that upstream miseconfig
        # matches. mise-tasks parses them with the TOML grammar, and
        # runtime/queries/mise-tasks/injections.scm injects each run script in
        # its shebang's language with bash as the default.
        (formatted "mise-tasks" fmt.taplo {
          scope = "source.mise-tasks";
          grammar = "toml";
          file-types = [ { glob = ".config/mise/toml/*.toml"; } ];
          roots = [ ];
          comment-token = "#";
          indent = {
            tab-width = 2;
            unit = "  ";
          };
          language-servers = [
            "taplo"
            "tombi"
          ];
        })
        (formatted "lua" fmt.stylua { language-servers = [ "lua-language-server" ]; })
        # treefmt leaves Dockerfiles to the hadolint linter. :format runs the
        # pinned dockerfmt that upstream names, and auto-format stays off.
        {
          name = "dockerfile";
          language-servers = [
            "docker-langserver"
            "docker-language-server"
          ];
          formatter.command = exe pkgs.dockerfmt;
        }
        {
          name = "systemd";
          language-servers = [ "systemd-lsp" ];
        }
        # tsq covers tree-sitter query files in runtime/queries and plugins.
        {
          name = "tsq";
          language-servers = [ "ts_query_ls" ];
        }
        # hurl files hold HTTP requests that the hurl CLI from ide.nix runs.
        (formatted "hurl" { command = lib.getExe' pkgs.hurl "hurlfmt"; } { })
        {
          name = "scheme";
          language-servers = [ "steel-language-server" ];
        }
      ];
}
