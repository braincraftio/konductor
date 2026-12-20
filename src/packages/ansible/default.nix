# src/packages/ansible/default.nix
# Ansible toolchain — engine + mitogen acceleration + linter.
#
# ansible-core runs from a python.withPackages environment that adds mitogen,
# httpx (with its http2 extra) and kubernetes to the binary-cached
# ansible-core. nixpkgs ansible-core propagates the `ansible` community
# package, so its bundled collections (ansible.utils, community.general, ...)
# and their Python dependencies (netaddr for the ansible.utils ip filters) are
# already in the environment.
# mitogen is the nixpkgs package (pkgs.konductor.pythonPackages.mitogen); pin
# it locally again only while nixpkgs lags the release Ansible requires. The
# serverscom.mitogen Galaxy collection exposes mitogen_linear as an FQCN
# strategy name.
#
# The wrapper bakes ANSIBLE_STRATEGY_PLUGINS,
# ANSIBLE_STRATEGY, and ANSIBLE_COLLECTIONS_PATH into all ansible
# binaries via --set-default (preserving per-run override capability:
# ANSIBLE_STRATEGY=linear ansible-playbook bootstrap.yml).

{
  pkgs,
  versions,
}:

let
  python3Packages = pkgs.konductor.pythonPackages;
  inherit (python3Packages) python;

  # mitogen — persistent remote Python interpreter + RPC.
  inherit (python3Packages) mitogen;

  ansibleCore = python3Packages.ansible-core;

  # ansible-core with mitogen + httpx[http2] + kubernetes importable.
  # withPackages composes the binary-cached packages; nothing is built.
  # Overriding ansible-core's extraPackages would rebuild ansible-core itself,
  # off the binary cache. The mitogen strategy runs connection: local modules
  # in this interpreter, so their Python dependencies are listed here.
  ansibleEnv = python.withPackages (
    _ps:
    [
      ansibleCore
      mitogen
      python3Packages.httpx
      python3Packages.kubernetes
    ]
    ++ python3Packages.httpx.optional-dependencies.http2
  );

  # Strategy plugin path.
  strategyPluginsPath = "${mitogen}/${python.sitePackages}/ansible_mitogen/plugins/strategy";

  # serverscom.mitogen Galaxy collection v1.4.1.
  serverscomMitogenCollection = pkgs.stdenvNoCC.mkDerivation {
    pname = "serverscom-mitogen-collection";
    inherit (versions.ansible.serverscomCollection) version;

    src = pkgs.fetchFromGitHub {
      owner = "serverscom";
      repo = "ansible-collection-mitogen";
      rev = versions.ansible.serverscomCollection.version;
      inherit (versions.ansible.serverscomCollection) hash;
    };

    dontBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/ansible_collections/serverscom/mitogen
      cp -r . $out/ansible_collections/serverscom/mitogen/
      runHook postInstall
    '';
  };

  # Wrapped ansible with mitogen strategy baked in. Only the ansible commands
  # are exposed: the environment's python3 stays off PATH, beside Konductor's
  # own interpreter. share/ (man pages, completions) comes from ansible-core.
  # PYTHONPATH is unset: a devshell's python setup hook exports one, and its
  # entries would shadow the environment's ansible-core and mitogen.
  ansibleWithMitogen =
    pkgs.runCommand "ansible-with-mitogen-${ansibleCore.version}"
      {
        nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
        inherit (ansibleCore) version;
        meta.mainProgram = "ansible";
      }
      ''
        mkdir -p $out/bin
        for bin in ansible ansible-playbook ansible-galaxy ansible-vault \
                    ansible-doc ansible-config ansible-inventory ansible-console \
                    ansible-pull ansible-test; do
          [ -e ${ansibleEnv}/bin/$bin ] || continue
          makeWrapper ${ansibleEnv}/bin/$bin $out/bin/$bin \
            --unset       PYTHONPATH \
            --set-default ANSIBLE_STRATEGY_PLUGINS "${strategyPluginsPath}" \
            --set-default ANSIBLE_STRATEGY         "serverscom.mitogen.mitogen_linear" \
            --prefix      ANSIBLE_COLLECTIONS_PATH : "${serverscomMitogenCollection}"
        done
        if [ -d ${ansibleCore}/share ]; then
          ln -s ${ansibleCore}/share $out/share
        fi
      '';

  # Hermetic ansible-lint wrapper.
  ansibleLint = import ../../config/linters/ansible-lint {
    inherit pkgs;
    ansibleEngine = ansibleWithMitogen;
  };
in
{
  packages = [
    ansibleWithMitogen
    ansibleLint.package
  ];

  package = ansibleWithMitogen;
  lint = ansibleLint.package;
  unwrapped = python3Packages.ansible-core;

  # Exposed for a-la-carte consumers (e.g., ansible repo's flake.nix).
  inherit mitogen serverscomMitogenCollection strategyPluginsPath;

  shellHook = "";
  env = { };

  meta = {
    description = "ansible-core (with mitogen ${mitogen.version} + httpx[http2]) plus the hermetic ansible-lint wrapper";
  };
}
