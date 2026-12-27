# src/lib/versions.nix
# Single Source of Truth for locally maintained releases and their hashes
#
# This file has no pkgs dependency. Pure data.
# Every devshell, container, VM, and module inherits from here.
# Keep each version, source URL, and source/dependency/platform hash together.
# Flake-input revisions and source narHashes remain authoritative in flake.lock.
#
# Schema: each record holds one canonical `version`. Language and k0s versions
# name the runtime series (Rust is an exact toolchain release); the nixpkgs
# attribute for each is derived from it in src/overlays/versions.nix
# (pkgs.konductor.*). Package version fields pin exact releases. Hashes attest
# source/dependency contents, not signatures. Platform hash keys describe
# available upstream artifacts, not necessarily the platforms supported by the
# complete Konductor flake. Banners and the website (.#versions-json) render
# `version` directly; presentation is not stored here.
#
# nixos.channel is the release of the locked nixpkgs input (its lib/.version).
# nixpkgs (sesameos/nightly, on nixos-unstable) and home-manager (its default
# branch) both track the unstable release, so a lock update that crosses a
# release changes this value; no input URL changes.

{
  nixos = {
    channel = "27.05";
    # Compatibility defaults for existing installations; not an upgrade pin.
    stateVersion = "26.05";
  };

  languages = {
    # The locked nixpkgs' default series (pkgs.python3), whose package set
    # cache.nixos.org serves. Another series compiles most of the environment,
    # polars and grpcio-tools included. checks.python-series fails on drift.
    python.version = "3.14";
    go.version = "1.27";
    node.version = "26";
    rust.version = "1.99.1";
  };

  ansible = {
    serverscomCollection = {
      version = "1.4.1";
      hash = "sha256-5wumT5QPI42/JCcNlQN8fiZf80QBGu1h6/uWYTiKgf4=";
    };
  };

  # Kubernetes distribution tooling — tip-of-spear policy.
  # k0s.version selects the series from the k0s-nix overlay (k0s_1_33..k0s_1_36);
  # the embedded Kubernetes version is coupled to k0s upstream (1.36.x ↔ k8s
  # 1.36.x) and is not managed here. k0sctl is pinned via src/overlays/k0s.nix
  # because nixpkgs channels lag upstream releases.
  kubernetes = {
    k0s.version = "1.36";
    k0sctl = {
      version = "0.35.0";
      hash = "sha256-5teqn7r2dM1R0tQRtG0k8gLTgpcRakIoHOHWAB5Dimc=";
      vendorHash = "sha256-IdKfyfUrv164wAEJBAYIZeJZ4CIjb0/UFtDJ/HePbSM=";
    };
  };

  image = {
    name = "ghcr.io/braincraftio/konductor";
  };

  # Terminal-embedded Chromium browser via kitty graphics protocol.
  # Packaged by src/overlays/terminal-browser.nix.
  terminal-browser = {
    version = "0.19.0";
    hashes = {
      x86_64-linux = "sha256-kkRmG3kFxS3x1Up7HoZHsxasgeMXPIspcbZXl3LR2ns=";
      aarch64-linux = "sha256-N4jRXAyAydsl4KzEUyp/JQsMaSB5qMmqpRfEvy0tZE8=";
      aarch64-darwin = "sha256-6kibtkqhuQ7b4ysmPo9+zJ2g4P2jjiAKp+/bPENrbjQ=";
    };
  };

  # Rust skills, references, and lint presets; packaged by
  # src/overlays/beautiful-rust.nix. version is the upstream plugin.json
  # version at rev. Bump rev, hash, and version together.
  beautiful-rust = {
    version = "1.6.0";
    rev = "b9718436d77ee7bcf17cdcb6aa27628feb95d97a"; # pragma: allowlist secret (public git revision)
    hash = "sha256-wXqdHFZ1BgdoVminLY0NvUAKwu1qLol+5bsAGWcggiU=";
  };

  # FlakeHub release publisher; built by src/overlays/flakehub-push.nix and
  # passed to the flakehub-push action as source-binary, so the action never
  # downloads its binary. rev must equal the DeterminateSystems/flakehub-push
  # SHA pinned in .github/actions/publish-flake/action.yml (wrapper and binary
  # from one commit). Bump rev, hash, and cargoHash together.
  flakehub-push = {
    version = "0.1.0";
    rev = "377e1b7e37762a6593d452bbe39e9b9b144e950e"; # pragma: allowlist secret (public git revision)
    hash = "sha256-Dx7gknRhU5l3c6XrIPcg7c7mzHQ+f0XvA3suhUebD0I=";
    cargoHash = "sha256-cOfjq+DiSkfvS+VzdZnklSci1uiBjaevdNsm5D7XO7o=";
  };

  # Pre-built VS Code in browser (x86_64-linux).
  # Packaged by src/overlays/code-server.nix.
  code-server = {
    version = "4.151.0";
    hash = "sha256-kd9qgWYVH/URs1Op5rVesHrFEMcvItHsK2KD6Xo73Ro=";
  };

  # BrainCraft fork, built by src/programs/forgejo/runner.nix; source
  # revision/narHash belong to the forgejo-runner-src input in flake.lock.
  # Update that input alongside this release record.
  forgejo-runner = {
    version = "12.5.3-braincraft";
    vendorHash = "sha256-zowZvsjg9k5XO12pip1SbOz3KXXqxFfnLF+y4cf8WOQ=";
  };

  # CLI and Python SDK share a release. Wheel paths are content-addressed.
  pulumi = {
    version = "3.283.0";
    cliHashes = {
      x86_64-linux = "sha256-S36zXs+Uke87uPYaLITyjr3vB7igTFMUD0VQ42QDkSU=";
      aarch64-linux = "sha256-0d02Qw0ItAjUVkZR5BLQuoG1fB68nbLb/7idb6tuYJw=";
      aarch64-darwin = "sha256-/mXLtGQbFWKILjh4zIB9OOuPZtM4nYBF/1fisHR1w1Q=";
    };
    url = "https://files.pythonhosted.org/packages/7b/fc/cfeb6f5a56b872263d4adae786f8fccbbbd25fc24651b301fcf0a83ca182/pulumi-3.283.0-py3-none-any.whl";
    hash = "sha256-gsGtxtS5rpCzh5OXdoIKHcgcvL0OzPPt0hqztK0ejy4=";
    providers = {
      kubernetes = {
        version = "4.35.2";
        pluginHashes = {
          x86_64-linux = "sha256-+gatIbqU+N+voDNl2YFze9IfEAWufIs2gJ38z2hpiaE=";
          aarch64-linux = "sha256-6AKotelNlYKwvCu70syQWSWhIWI45jiVlJAcJ/NzojA=";
          aarch64-darwin = "sha256-rnaV7EuUuS5mdrdXbmKqPmCq1Y3u8KaaoHurBS3iwM8=";
        };
        url = "https://files.pythonhosted.org/packages/81/29/b030e2f03eec11bd867c8998404c55f3aaca88f04535ac120db3d509f166/pulumi_kubernetes-4.35.2-py3-none-any.whl";
        hash = "sha256-SVp+HZeHDaDTkIuxS1WtX4x2xV1CqwZ4mcPUnCv6DZs=";
      };
      tls = {
        version = "5.6.4";
        pluginHashes = {
          x86_64-linux = "sha256-0YrzqpPcbK9zFJ7I2LLC+bsuwgfILaD+Gkj4YPuUKDo=";
          aarch64-linux = "sha256-jn/hp/tMTMgXD9fnpq0YIa3QPe0enyITekqnMPbbxPU=";
          aarch64-darwin = "sha256-BI47KO6WFzcV58gA0BPytZH/nOVLAD92ox03cnsW4wA=";
        };
        url = "https://files.pythonhosted.org/packages/00/cd/8ad374d2d4c3e791a4df621b9cc394e9cbf7254a434315e696293a168798/pulumi_tls-5.6.4-py3-none-any.whl";
        hash = "sha256-+l23b9c6l8Vvn7IR1u5urU4FEUAQL+e+7cIlg8gqg1M=";
      };
      docker-build = {
        version = "0.0.23";
        pluginHashes = {
          x86_64-linux = "sha256-6WEUi/ZTC357dfxAM1QmINOWeeUALgbIPEjJqtnLwgo=";
          aarch64-linux = "sha256-B5wfP+5W8TE8CojKQ6eq5xm0VSDb6dBzicuh76bQMv4=";
          aarch64-darwin = "sha256-VYs9QkCWWS23aFcFQOwFECXaA9MF4yMtjqIi2vI5ceE=";
        };
        url = "https://files.pythonhosted.org/packages/cc/68/e11b40a8f2f976d9aa972fcd1721e08df96852c8097c1a0551aafe907a83/pulumi_docker_build-0.0.23-py3-none-any.whl";
        hash = "sha256-Eoft8hl5Cuds7syvzmqJFIoMJXBs/Qqk0XynDELSGL4=";
      };
      cloudflare = {
        version = "6.25.0";
        pluginHashes = {
          x86_64-linux = "sha256-dFSniP2g8dJp0A0SSWA6coxq9Z/gcHxeidpP5x1y2Yw=";
          aarch64-linux = "sha256-kp11kQ0o9wZt+fjL2myZdAU5NRgeXt3pRAkp+YBpEkY=";
          aarch64-darwin = "sha256-pg96tzXyaCjpiqn+5loVJhf5esdujtbnk6OTpdWXSmc=";
        };
        url = "https://files.pythonhosted.org/packages/2d/ee/d3aed87f469954a67db2f20acb06794dc99cec9a088282da1c8d82d5f497/pulumi_cloudflare-6.25.0-py3-none-any.whl";
        hash = "sha256-IAAbUhIiEPA57j/RuFrDsyrUD7lbVdjYgOGGjSEyVbY=";
      };
      random = {
        version = "4.21.7";
        pluginHashes = {
          x86_64-linux = "sha256-ZKXYYxH0MW1QNpBOPRyP1M/YyKlxPPnpf+ViWuu1R8Q=";
          aarch64-linux = "sha256-hTYeLbRXto29lFQN+8cZPfAxVFIP8wMnPVbz7nvi00I=";
          aarch64-darwin = "sha256-L5BlIFZna9hjMIqUCC7/+45jjmrgHp8rwM7Co5jJQ68=";
        };
        url = "https://files.pythonhosted.org/packages/df/27/cc14271691c8f9879240b593970ec84d833e445a259a1bdba25c0a5b0cec/pulumi_random-4.21.7-py3-none-any.whl";
        hash = "sha256-2+FEiK1i6x03HSiiRSrQplRIiW981fcizZRcp5kCAew=";
      };
      aws = {
        version = "7.58.0";
        pluginHashes = {
          x86_64-linux = "sha256-xCN5eQcEjg70JBFkIfc6JXYMBZylAruSGYw5Wl2CFNE=";
          aarch64-linux = "sha256-UaVWAYyQB8GND6XXC+BnwLQGGKf73IV8AJDnDOrjgc0=";
          aarch64-darwin = "sha256-z4YKrF62bDqpbp0+kzNjNJebG+GadugT07L5x1+qk7c=";
        };
        url = "https://files.pythonhosted.org/packages/8d/3c/7c29176981f070eb37f3b5e13ebe5c65c68354589ee939be2afe34064c7b/pulumi_aws-7.58.0-py3-none-any.whl";
        hash = "sha256-w6O6cwY3gYtYwwSRPx4tG96mUIv/1wHeLvygUD03YB0=";
      };
    };
  };

  # Prettier Astro plugin; built by src/config/formatters/prettier/astro-plugin.nix.
  # hash = npm tarball, npmDepsHash = fetchNpmDeps over the vendored lockfile.
  # Refresh both with: nix run .#update-prettier-astro-lock [-- VERSION]
  prettier-plugin-astro = {
    version = "1.1.2";
    hash = "sha256-FZniSOPpTjZN+fNfnXSyfVIUDcsknOV08HBoSCikcho=";
    npmDepsHash = "sha256-JPRDAsp/Nh2jiXMvRUKknsRCp6vJ8we1AbNMizdwDR0=";
  };

  # Shareable stylelint configs resolved by the stylelint wrapper from the
  # store (src/config/linters/stylelint). Both are dependency-free npm tarballs
  # whose peer range must accept the nixpkgs stylelint major: standard extends
  # recommended; bump them together within one stylelint major.
  stylelint-config = {
    standard = {
      version = "41.1.0";
      hash = "sha256-65AAoUpaAf9YNwxmsiRWp/+LNCaueCTBLyxKLBJghuU=";
    };
    recommended = {
      version = "19.1.0";
      hash = "sha256-+xkSej9xaefQZjh0BBR6YAueAQTd1EnCMjGbY4xT2Sk=";
    };
  };

  # Starship config JSON schema at tag v<version>, fetched by the taplo wrapper
  # (src/config/formatters/taplo) to validate starship.toml offline. version
  # must equal the packaged pkgs.starship.version; evaluation fails on drift.
  # Refresh with: nix run .#update-artifacts
  starship-schema = {
    version = "1.28.1";
    hash = "sha256-21csCyVUCgpgFSAGe73R6WeY9oba08FFO/P0tfiAEO4=";
  };

  # Python type checker wheel, consumed by src/packages/pulumi.nix.
  pyright = {
    version = "1.1.414";
    url = "https://files.pythonhosted.org/packages/d7/ba/18b6e682ead424ad24bcc134339ae5d1b931cd9ae260540592a058a91279/pyright-1.1.414-py3-none-any.whl";
    hash = "sha256-KmtLMpjJ7sF0xe2DvTON5u7oLfKZLz4ZMOYZnTgb428=";
  };

  nix = {
    minimum = "2.24.0";
    recommended = "2.35.3";
  };
}
