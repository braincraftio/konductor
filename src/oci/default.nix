# src/oci/default.nix
# OCI container target

{
  pkgs,
  lib,
  inputs,
  nix2container,
}:

let
  versions = import ../lib/versions.nix;
  users = import ../lib/users.nix;
  env = import ../lib/env.nix;
  shellContent = import ../lib/shell-content.nix { inherit lib; };

  # Catppuccin theme sources from catppuccin/nix flake
  catppuccinSources = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};

  # Config provides wrapped linters/formatters with hermetic configuration
  # This is REQUIRED - unwrapped tools violate configuration standards
  config = import ../config {
    inherit
      pkgs
      lib
      versions
      catppuccinSources
      ;
  };

  # Import packages with wrapped config (hermetic linters/formatters)
  packages = import ../packages {
    inherit
      pkgs
      lib
      config
      versions
      ;
  };

  # Import programs (helix, tuios, rex) - same as flake devShells
  programs = import ../programs {
    inherit
      pkgs
      lib
      inputs
      config
      ;
    inherit (packages) languages;
  };

  # Nix build users configuration
  nixbld = {
    gid = 30000;
    startUid = 30001;
    count = 32;
  };

  # Generate nixbld user entries for passwd
  nixbldPasswdEntries = lib.concatMapStrings (
    i:
    "nixbld${toString i}:x:${
      toString (nixbld.startUid + i - 1)
    }:${toString nixbld.gid}:Nix build user ${toString i}:/var/empty:/sbin/nologin\n"
  ) (lib.range 1 nixbld.count);

  # Generate nixbld user entries for shadow
  nixbldShadowEntries = lib.concatMapStrings (i: "nixbld${toString i}:!:1::::::\n") (
    lib.range 1 nixbld.count
  );

  # System configuration files
  passwdFile = pkgs.writeTextDir "etc/passwd" ''
    root:x:0:0:root:/root:/bin/bash
    nobody:x:65534:65534:Nobody:/nonexistent:/sbin/nologin
    kc2:x:${toString users.kc2.uid}:${toString users.kc2.gid}:${users.kc2.gecos}:${users.kc2.home}:${users.kc2.shell}
    kc2admin:x:${toString users.kc2admin.uid}:${toString users.kc2admin.gid}:${users.kc2admin.gecos}:${users.kc2admin.home}:${users.kc2admin.shell}
    runner:x:${toString users.runner.uid}:${toString users.runner.gid}:${users.runner.gecos}:${users.runner.home}:${users.runner.shell}
    ${nixbldPasswdEntries}'';

  # Generate nixbld group members list
  nixbldMembers = lib.concatStringsSep "," (
    map (i: "nixbld${toString i}") (lib.range 1 nixbld.count)
  );

  groupFile = pkgs.writeTextDir "etc/group" ''
    root:x:0:
    wheel:x:10:kc2admin
    docker:x:999:kc2,kc2admin,runner
    libvirtd:x:998:kc2,kc2admin,runner
    kvm:x:997:kc2,kc2admin,runner
    nobody:x:65534:
    kc2:x:${toString users.kc2.gid}:
    kc2admin:x:${toString users.kc2admin.gid}:kc2
    runner:x:${toString users.runner.gid}:
    nixbld:x:${toString nixbld.gid}:${nixbldMembers}
  '';

  shadowFile = pkgs.writeTextDir "etc/shadow" ''
    root:!:1::::::
    nobody:!:1::::::
    kc2:!:1::::::
    kc2admin:!:1::::::
    runner:!:1::::::
    ${nixbldShadowEntries}'';

  gshadowFile = pkgs.writeTextDir "etc/gshadow" ''
    root:x::
    wheel:x::kc2admin
    docker:x::kc2,kc2admin,runner
    libvirtd:x::kc2,kc2admin,runner
    kvm:x::kc2,kc2admin,runner
    nobody:x::
    kc2:x::
    kc2admin:x::
    runner:x::
    nixbld:x::${nixbldMembers}
  '';

  sudoersFile = pkgs.writeTextDir "etc/sudoers.d/konductor" ''
    # Konductor sudoers configuration
    kc2admin ALL=(ALL:ALL) NOPASSWD: ALL
    %wheel ALL=(ALL:ALL) NOPASSWD: ALL
    # Runner CI/CD permissions for docker and nix
    runner ALL=(ALL) NOPASSWD: /bin/docker, /bin/nix, /bin/nix-build, /bin/nix-shell, /bin/nix-env
  '';

  nsswitchFile = pkgs.writeTextDir "etc/nsswitch.conf" ''
    passwd:    files
    group:     files
    shadow:    files
    hosts:     files dns
    networks:  files
    protocols: files
    services:  files
    ethers:    files
    rpc:       files
  '';

  # PAM Configuration
  pamSudo = pkgs.writeTextDir "etc/pam.d/sudo" ''
    auth       sufficient   pam_rootok.so
    auth       sufficient   pam_permit.so
    account    sufficient   pam_permit.so
    session    optional     pam_permit.so
  '';

  pamSu = pkgs.writeTextDir "etc/pam.d/su" ''
    auth       sufficient   pam_rootok.so
    auth       sufficient   pam_permit.so
    account    sufficient   pam_permit.so
    session    optional     pam_permit.so
  '';

  pamOther = pkgs.writeTextDir "etc/pam.d/other" ''
    auth       sufficient   pam_rootok.so
    auth       sufficient   pam_permit.so
    account    sufficient   pam_permit.so
    session    optional     pam_permit.so
  '';

  # Skeleton files using centralized shell content (standalone version with env exports)
  skelFiles = pkgs.runCommand "etc-skel" { } ''
        mkdir -p $out/etc/skel/.config $out/etc/skel/.cache $out/etc/skel/.local/share $out/etc/skel/.local/state $out/etc/skel/.local/bin

        cat > $out/etc/skel/.bashrc <<'EOF'
    ${shellContent.bashrcContentStandalone}
    EOF

        cat > $out/etc/skel/.bash_profile <<'EOF'
    ${shellContent.bashProfileContent}
    EOF

        cat > $out/etc/skel/.inputrc <<'EOF'
    ${shellContent.inputrcContent}
    EOF

        # Note: .gitconfig is NOT in skel - git config is at system level in /etc/gitconfig
        cat > $out/etc/skel/.config/starship.toml <<'EOF'
    ${config.shell.starship.configContent}
    EOF

        chmod 644 $out/etc/skel/.bashrc $out/etc/skel/.bash_profile $out/etc/skel/.inputrc
        chmod 644 $out/etc/skel/.config/starship.toml
  '';

  # Profile script with welcome message
  profileScript = pkgs.writeTextDir "etc/profile.d/konductor.sh" shellContent.welcomeMessageContent;

  # Home directories
  homeDirectories = pkgs.runCommand "home-directories" { } ''
    mkdir -p $out/home/kc2/.config $out/home/kc2/.cache/starship $out/home/kc2/.local/share $out/home/kc2/.local/state $out/home/kc2/.local/bin
    mkdir -p $out/home/kc2admin/.config $out/home/kc2admin/.cache/starship $out/home/kc2admin/.local/share $out/home/kc2admin/.local/state $out/home/kc2admin/.local/bin
    mkdir -p $out/home/runner/.config $out/home/runner/.cache/starship $out/home/runner/.local/share $out/home/runner/.local/state $out/home/runner/.local/bin
    mkdir -p $out/root/.cache/starship

    for user in kc2 kc2admin runner; do
      cp ${skelFiles}/etc/skel/.bashrc $out/home/$user/
      cp ${skelFiles}/etc/skel/.bash_profile $out/home/$user/
      cp ${skelFiles}/etc/skel/.inputrc $out/home/$user/
      # Note: .gitconfig not copied - git uses /etc/gitconfig (system level)
      cp ${skelFiles}/etc/skel/.config/starship.toml $out/home/$user/.config/
    done

    cp ${skelFiles}/etc/skel/.bashrc $out/root/
    cp ${skelFiles}/etc/skel/.bash_profile $out/root/

    chmod -R u+rwX,go+rX $out/home/kc2 $out/home/kc2admin $out/home/runner $out/root
  '';

  # Standard directories
  standardDirs = pkgs.runCommand "standard-dirs" { } ''
    mkdir -p $out/tmp $out/var/empty
    chmod 1777 $out/tmp
  '';

  # Nix configuration for containers
  nixConf = pkgs.writeTextDir "etc/nix/nix.conf" ''
    experimental-features = nix-command flakes
    sandbox = false
    filter-syscalls = false
    extra-substituters = https://nix-community.cachix.org
    extra-trusted-public-keys = nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
  '';

  # Pre-configured flake registry
  nixRegistry = pkgs.writeTextDir "etc/nix/registry.json" (
    builtins.toJSON {
      version = 2;
      flakes = [
        {
          from = {
            type = "indirect";
            id = "konductor";
          };
          to = {
            type = "github";
            owner = "braincraftio";
            repo = "konductor";
          };
        }
      ];
    }
  );

  # Git system-level configuration (/etc/gitconfig)
  # User ~/.gitconfig can override - keeps credential helpers at system level with stable paths
  gitconfigFile = pkgs.writeTextDir "etc/gitconfig" ''
    [init]
        defaultBranch = main
    [core]
        editor = ${env.EDITOR}
        pager = bat
    [color]
        ui = auto
    [pull]
        rebase = true
    [credential]
        helper =
        helper = cache --timeout=3600
    [credential "https://github.com"]
        helper =
        helper = !gh auth git-credential
    [credential "https://gist.github.com"]
        helper =
        helper = !gh auth git-credential
    [credential "https://git.braincraft.io"]
        helper =
        helper = cache --timeout=3600
    [alias]
        st = status
        co = checkout
        br = branch
        ci = commit
        lg = log --oneline --graph --decorate
    [safe]
        directory = /opt/konductor
        directory = /workspace
        directory = *
  '';

  # Root filesystem combining all system files
  rootEnv = pkgs.buildEnv {
    name = "konductor-root";
    paths =
      packages.default
      ++ programs.helix.packages
      ++ programs.tuios.packages
      ++ programs.rex.packages
      ++ [
        passwdFile
        groupFile
        shadowFile
        gshadowFile
        sudoersFile
        nsswitchFile
        pamSudo
        pamSu
        pamOther
        skelFiles
        profileScript
        homeDirectories
        standardDirs
        pkgs.dockerTools.caCertificates
        pkgs.sudo
        pkgs.linux-pam
        # Nix for on-the-fly environment switching
        pkgs.nix
        pkgs.cachix
        nixConf
        nixRegistry
        gitconfigFile
      ];
    pathsToLink = [ "/" ];
  };

  # Permission rules for setuid and file ownership
  permissionRules = [
    {
      path = pkgs.sudo;
      regex = ".*/bin/sudo$";
      mode = "4755";
      uid = 0;
      gid = 0;
    }
    {
      path = shadowFile;
      regex = ".*/etc/shadow$";
      mode = "0640";
      uid = 0;
      gid = 0;
    }
    {
      path = gshadowFile;
      regex = ".*/etc/gshadow$";
      mode = "0640";
      uid = 0;
      gid = 0;
    }
    {
      path = sudoersFile;
      regex = ".*/etc/sudoers.d/konductor$";
      mode = "0440";
      uid = 0;
      gid = 0;
    }
    {
      path = homeDirectories;
      regex = ".*/home/kc2(/.*)?$";
      inherit (users.kc2) uid gid;
    }
    {
      path = homeDirectories;
      regex = ".*/home/kc2admin(/.*)?$";
      inherit (users.kc2admin) uid gid;
    }
    {
      path = homeDirectories;
      regex = ".*/home/runner(/.*)?$";
      inherit (users.runner) uid gid;
    }
    {
      path = homeDirectories;
      regex = ".*/root(/.*)?$";
      uid = 0;
      gid = 0;
    }
  ];

in
{
  # Konductor OCI Image
  image = nix2container.buildImage {
    name = "ghcr.io/braincraftio/konductor";
    tag = "latest";

    perms = permissionRules;
    copyToRoot = [ rootEnv ];

    config = {
      Env = [
        "PATH=/bin"
        "SSL_CERT_FILE=${env.SSL_CERT_FILE}"
        "NIX_SSL_CERT_FILE=${env.NIX_SSL_CERT_FILE}"
        "LANG=C.UTF-8"
        "LC_ALL=C.UTF-8"
        "HOME=/home/kc2"
        "USER=kc2"
        "TERM=${env.TERM}"
        "EDITOR=${env.EDITOR}"
        "VISUAL=${env.VISUAL}"
        "PAGER=${env.PAGER}"
        "BAT_STYLE=${env.BAT_STYLE}"
        # tuios configuration path
        "KONDUCTOR_TUIOS_CONFIG=${programs.tuios.env.KONDUCTOR_TUIOS_CONFIG}"
        # The image root is the buildEnv, so its terminfo database sits at
        # /share/terminfo, outside ncurses' compiled-in search. Rex claims
        # xterm-rex only when this search finds the entry. The trailing
        # empty element keeps the compiled-in defaults.
        "TERMINFO_DIRS=/share/terminfo:"
      ];
      WorkingDir = "/workspace";
      User = "${toString users.kc2.uid}:${toString users.kc2.gid}";
      Entrypoint = [
        "/bin/bash"
        "-l"
      ];
      Cmd = [ ];
      Volumes = {
        "/workspace" = { };
      };
      Labels = {
        "org.opencontainers.image.title" = "Konductor";
        "org.opencontainers.image.description" = "Polyglot development environment";
        "org.opencontainers.image.source" = "https://github.com/braincraftio/konductor";
        "org.opencontainers.image.licenses" = "MIT";
        "org.opencontainers.image.vendor" = "BrainCraft.io";
      };
    };

    maxLayers = 256;
  };
}
