# src/packages/ansible/default.nix
# Ansible toolchain — engine + mitogen acceleration + linter.
#
# ansible-core runs from a python.withPackages environment that adds mitogen,
# httpx and kubernetes to the binary-cached ansible-core.
# mitogen is built from the versions.nix pin (nixos-25.11 ships 0.3.33, too
# old for Ansible 14). The serverscom.mitogen Galaxy collection exposes
# mitogen_linear as an FQCN strategy name.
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
  # Zero runtime deps beyond stdlib + setuptools.
  mitogen = python3Packages.buildPythonPackage {
    pname = "mitogen";
    inherit (versions.ansible.mitogen) version;
    pyproject = true;

    src = pkgs.fetchFromGitHub {
      owner = "mitogen-hq";
      repo = "mitogen";
      tag = "v${versions.ansible.mitogen.version}";
      inherit (versions.ansible.mitogen) hash;
    };

    build-system = [ python3Packages.setuptools ];
    doCheck = false;
    pythonImportsCheck = [ "mitogen" ];
  };

  ansibleCore = python3Packages.ansible-core;

  # ansible-core with mitogen + httpx + kubernetes importable. withPackages
  # composes the binary-cached ansible-core, httpx and kubernetes with the
  # pinned mitogen; only mitogen is built. Overriding ansible-core's
  # extraPackages would rebuild ansible-core itself, off the binary cache.
  ansibleEnv = python.withPackages (_ps: [
    ansibleCore
    mitogen
    python3Packages.httpx
    python3Packages.kubernetes
  ]);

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
    description = "ansible-core (with mitogen ${versions.ansible.mitogen.version} + httpx) plus the hermetic ansible-lint wrapper";
  };
}
