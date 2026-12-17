# src/modules/pki.nix
# Konductor PKI - VM identity and certificate chain of trust
#
# Uses the Python PKI package (src/pki/) with the cryptography library
# to generate X.509 certificates with P-384 CA keys and P-256 leaf keys.
#
# Provides two certificate authorities:
# 1. VM-local CA: Self-generated identity for the VM (*.konductor.arpa or custom FQDN)
# 2. Hypervisor CA: Mounted from parent cluster (cloud-init or volume mount)
#
# Both coexist and can be used independently by downstream consumers (Pulumi, etc.)
#
# Directory structure:
#   /etc/konductor/pki/
#   ├── vm/                 # VM-local identity (generated on first boot)
#   │   ├── ca.crt          # VM CA certificate
#   │   ├── ca.key          # VM CA private key
#   │   ├── wildcard.crt    # Wildcard certificate for VM FQDN
#   │   └── wildcard.key    # Wildcard private key
#   ├── hypervisor/         # Mounted from parent (optional)
#   │   ├── ca.crt          # Parent cluster CA certificate
#   │   └── tls.key         # Parent cluster CA key (optional, cert-manager naming)
#   └── bundle/
#       └── ca-bundle.crt   # Combined: system + vm + hypervisor CAs
#
# Usage in Pulumi:
#   ca_source: "provided"
#   ca_certificate_base64: $(base64 -w0 /etc/konductor/pki/vm/ca.crt)
#   ca_private_key_base64: $(base64 -w0 /etc/konductor/pki/vm/ca.key)

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.konductor.pki;

  # Default domain based on hostname or fallback
  defaultDomain =
    if config.networking.hostName != "localhost" then
      "${config.networking.hostName}.arpa"
    else
      "konductor.arpa";

  # Python with cryptography for X.509 cert generation
  pythonWithCrypto = pkgs.python3.withPackages (ps: [ ps.cryptography ]);
  pythonPki = "${pythonWithCrypto}/bin/python3";

in
{
  options.konductor.pki = {
    enable = lib.mkEnableOption "Konductor PKI provisioning";

    domain = lib.mkOption {
      type = lib.types.str;
      default = defaultDomain;
      description = ''
        Domain for VM identity certificates.
        Default: {hostname}.arpa (e.g., konductor.arpa)
        Wildcard cert will be generated as *.{domain}
      '';
    };

    organization = lib.mkOption {
      type = lib.types.str;
      default = "Konductor";
      description = "Organization name for CA certificate subject";
    };

    organizationalUnit = lib.mkOption {
      type = lib.types.str;
      default = "Infrastructure";
      description = "Organizational unit for CA certificate subject";
    };

    caValidityDays = lib.mkOption {
      type = lib.types.int;
      default = 3650; # 10 years
      description = "Validity period for CA certificate in days";
    };

    certValidityDays = lib.mkOption {
      type = lib.types.int;
      default = 365; # 1 year
      description = "Validity period for wildcard certificate in days";
    };

    keyAlgorithm = lib.mkOption {
      type = lib.types.enum [
        "ec"
        "rsa"
      ];
      default = "ec";
      description = "Key algorithm: ec (P-384 CA, P-256 leaf) or rsa (4096-bit)";
    };

    hypervisorCaPath = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Path to hypervisor CA certificate (mounted from parent cluster).
        If null, only VM-local CA is used.
        Can be set via cloud-init or volume mount.
      '';
    };

    hypervisorKeyPath = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Path to hypervisor CA private key (optional).
        Only needed if VM should sign certs as intermediate CA.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment = {
      # Keep openssl for manual debugging; cryptography comes via languages.nix
      systemPackages = [ pkgs.openssl ];

      # Environment variables pointing to PKI paths
      variables = {
        KONDUCTOR_VM_CA_CERT = "/etc/konductor/pki/vm/ca.crt";
        KONDUCTOR_VM_CA_KEY = "/etc/konductor/pki/vm/ca.key";
        KONDUCTOR_VM_WILDCARD_CERT = "/etc/konductor/pki/vm/wildcard.crt";
        KONDUCTOR_VM_WILDCARD_KEY = "/etc/konductor/pki/vm/wildcard.key";
        KONDUCTOR_CA_BUNDLE = "/etc/konductor/pki/bundle/ca-bundle.crt";
      };

      # Profile script for easy access
      etc."profile.d/konductor-pki.sh".text = ''
        # Konductor PKI environment
        export KONDUCTOR_VM_CA_CERT="/etc/konductor/pki/vm/ca.crt"
        export KONDUCTOR_VM_CA_KEY="/etc/konductor/pki/vm/ca.key"
        export KONDUCTOR_VM_WILDCARD_CERT="/etc/konductor/pki/vm/wildcard.crt"
        export KONDUCTOR_VM_WILDCARD_KEY="/etc/konductor/pki/vm/wildcard.key"
        export KONDUCTOR_CA_BUNDLE="/etc/konductor/pki/bundle/ca-bundle.crt"

        # Helpers for Pulumi integration
        konductor-ca-base64() {
          if [ -f "$KONDUCTOR_VM_CA_CERT" ] && [ -f "$KONDUCTOR_VM_CA_KEY" ]; then
            echo "ca_certificate_base64: $(base64 -w0 "$KONDUCTOR_VM_CA_CERT")"
            echo "ca_private_key_base64: $(base64 -w0 "$KONDUCTOR_VM_CA_KEY")"
          else
            echo "Error: VM CA not generated yet" >&2
            return 1
          fi
        }

        konductor-ca-status() {
          PYTHONPATH=/opt/konductor/src/src python3 -m pki status
        }
      '';
    };

    systemd = {
      # Create PKI directory structure
      tmpfiles.rules = [
        "d /etc/konductor/pki 0755 root root -"
        "d /etc/konductor/pki/vm 0755 root root -"
        "d /etc/konductor/pki/signed 0755 root root -"
        "d /etc/konductor/pki/hypervisor 0755 root root -"
        "d /etc/konductor/pki/bundle 0755 root root -"
      ];

      # Systemd path watcher for certificate rotation
      paths.konductor-pki-trust = lib.mkIf (cfg.hypervisorCaPath != null) {
        description = "Watch for PKI changes at mount point";
        wantedBy = [ "multi-user.target" ];

        pathConfig = {
          PathChanged = [
            (toString cfg.hypervisorCaPath)
          ]
          ++ lib.optional (cfg.hypervisorKeyPath != null) (toString cfg.hypervisorKeyPath);
          Unit = "konductor-pki-refresh.service";
        };
      };

      services = {
        # =====================================================================
        # VM-local CA Generation
        # =====================================================================
        # Generates self-signed CA and wildcard certificate on first boot.
        # Uses Python PKI package with cryptography library.
        # Idempotent: only runs if ca.crt doesn't exist.
        konductor-pki-vm = {
          description = "Generate Konductor VM-local PKI";
          after = [ "local-fs.target" ];
          before = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];

          # git is required by the Python PKI fingerprint module to read
          # build provenance from /opt/konductor/src/.git
          path = [ pkgs.git ];

          unitConfig = {
            ConditionPathExists = "!/etc/konductor/pki/vm/ca.crt";
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            Environment = [
              "PYTHONPATH=/opt/konductor/src/src"
            ];
            ExecStart = pkgs.writeShellScript "generate-vm-pki" ''
              set -euo pipefail

              echo "Generating Konductor VM PKI via python3 -m pki generate"

              ${pythonPki} -m pki generate \
                --domain "${cfg.domain}" \
                --org "${cfg.organization}" \
                --ou "${cfg.organizationalUnit}" \
                --ca-days ${toString cfg.caValidityDays} \
                --cert-days ${toString cfg.certValidityDays}

              echo "VM PKI generation complete"

              # Output status to serial console for build attestation
              ${pythonPki} -m pki status | tee /dev/ttyS0 2>/dev/null || true
            '';
          };
        };

        # =====================================================================
        # Tier 2: Hypervisor-Signed Certificate Generation
        # =====================================================================
        # Generates wildcard certificate signed by hypervisor CA (if available).
        # This is Tier 2 in the certificate precedence hierarchy:
        #   Tier 1: Cluster-provided (future)
        #   Tier 2: Hypervisor-signed (this service)
        #   Tier 3: Self-signed (konductor-pki-vm above)
        #
        # Runs after VM PKI generation to ensure Tier 3 fallback always exists.
        # Creates /etc/konductor/pki/signed/wildcard.{crt,key} if hypervisor CA
        # is mounted at /mnt/pki/ca.{crt,key}.
        konductor-pki-signed = {
          description = "Cross-sign VM CA with hypervisor CA (Tier 2 upgrade)";
          # Wait for:
          # - konductor-pki-vm: Tier 3 self-signed CA must exist first
          # - konductor-mount@pki: hypervisor CA disk must be mounted at /mnt/pki/
          after = [
            "local-fs.target"
            "konductor-pki-vm.service"
            "konductor-mount@pki.service"
          ];
          wantedBy = [ "multi-user.target" ];

          # git is required by the Python PKI fingerprint module to read
          # build provenance from /opt/konductor/src/.git
          path = [ pkgs.git ];

          # Only run if hypervisor CA key is mounted
          unitConfig = {
            ConditionPathExists = "/mnt/pki/tls.key";
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            Environment = [
              "PYTHONPATH=/opt/konductor/src/src"
            ];
            ExecStart = pkgs.writeShellScript "generate-signed-pki" ''
              set -euo pipefail

              echo "=========================================="
              echo "Konductor Tier 2: Cross-Sign VM CA"
              echo "=========================================="

              # Verify hypervisor CA is available at mount point
              if [ ! -f /mnt/pki/tls.key ] || [ ! -f /mnt/pki/ca.crt ]; then
                echo "✗ Hypervisor CA not available at /mnt/pki/ - skipping"
                exit 0
              fi

              echo "✓ Hypervisor CA available at /mnt/pki/"

              # Check if VM CA is already cross-signed (issuer != subject)
              VM_CA="/etc/konductor/pki/vm/ca.crt"
              if [ -f "$VM_CA" ]; then
                SUBJECT=$(${pkgs.openssl}/bin/openssl x509 -in "$VM_CA" -noout -subject 2>/dev/null | sed 's/subject=//')
                ISSUER=$(${pkgs.openssl}/bin/openssl x509 -in "$VM_CA" -noout -issuer 2>/dev/null | sed 's/issuer=//')
                if [ "$SUBJECT" != "$ISSUER" ]; then
                  echo "✓ VM CA already cross-signed"
                  echo "  Subject: $SUBJECT"
                  echo "  Issuer:  $ISSUER"
                  exit 0
                fi
                echo "  VM CA is self-signed - upgrading to intermediate CA"
              fi

              # Cross-sign: regenerate VM CA as intermediate signed by hypervisor CA.
              # cmd_generate --force detects /mnt/pki/{ca.crt,tls.key} and uses
              # _build_cross_signed_ca() to produce an intermediate CA with:
              #   - pathLenConstraint=0
              #   - Authority Key Identifier linking to hypervisor CA
              #   - Full provenance OID extensions from /.konductor
              # Then generates a new wildcard signed by the intermediate CA.
              # All output goes to /etc/konductor/pki/vm/{ca,wildcard}.{crt,key}
              ${pythonPki} -m pki generate \
                --force \
                --domain "${cfg.domain}" \
                --org "${cfg.organization}" \
                --ou "${cfg.organizationalUnit}" \
                --ca-days ${toString cfg.caValidityDays} \
                --cert-days ${toString cfg.certValidityDays}

              # Verify the full chain: wildcard → VM CA (intermediate) → hypervisor CA
              if ${pkgs.openssl}/bin/openssl verify \
                -CAfile /mnt/pki/ca.crt \
                -untrusted /etc/konductor/pki/vm/ca.crt \
                /etc/konductor/pki/vm/wildcard.crt >/dev/null 2>&1; then
                echo "✓ Chain verified: wildcard → VM CA → hypervisor CA"
              else
                echo "✗ Chain verification FAILED"
                exit 1
              fi

              echo "=========================================="
              echo "Tier 2: Cross-Sign Complete"
              echo "=========================================="
            '';
          };
        };

        # =====================================================================
        # PKI Permissions
        # =====================================================================
        # Sets wildcard cert/key group to kc2 so per-user services can read them.
        # Runs unconditionally (no ConditionPathExists guard) because certs may
        # be baked into the image at build time, skipping konductor-pki-vm.
        konductor-pki-permissions = {
          description = "Set Konductor PKI file permissions";
          after = [
            "konductor-pki-vm.service"
            "konductor-pki-signed.service"
          ];
          wantedBy = [ "multi-user.target" ];

          unitConfig = {
            ConditionPathExists = "/etc/konductor/pki/vm/wildcard.key";
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = pkgs.writeShellScript "set-pki-permissions" ''
              set -euo pipefail

              # Tier 3: VM self-signed (always present)
              if [ -f /etc/konductor/pki/vm/wildcard.key ]; then
                chgrp kc2 /etc/konductor/pki/vm/wildcard.key /etc/konductor/pki/vm/wildcard.crt
                chmod 640 /etc/konductor/pki/vm/wildcard.key
                chmod 644 /etc/konductor/pki/vm/wildcard.crt
                echo "✓ Tier 3 permissions: wildcard.key 640 root:kc2, wildcard.crt 644 root:kc2"
              fi

              # Tier 2: Hypervisor-signed (if present)
              if [ -f /etc/konductor/pki/signed/wildcard.key ]; then
                chgrp kc2 /etc/konductor/pki/signed/wildcard.key /etc/konductor/pki/signed/wildcard.crt
                chmod 640 /etc/konductor/pki/signed/wildcard.key
                chmod 644 /etc/konductor/pki/signed/wildcard.crt
                echo "✓ Tier 2 permissions: wildcard.key 640 root:kc2, wildcard.crt 644 root:kc2"
              fi

              echo "PKI permissions set complete"
            '';
          };
        };

        # =====================================================================
        # Hypervisor CA Import (if mounted)
        # =====================================================================
        # Imports hypervisor CA from mount point using Python PKI package.
        # Runs after cloud-init in case CA is injected via user-data.
        konductor-pki-hypervisor = lib.mkIf (cfg.hypervisorCaPath != null) {
          description = "Import Konductor hypervisor CA";
          after = [
            "local-fs.target"
            "konductor-mount@pki.service"
          ];
          wantedBy = [ "multi-user.target" ];

          # git: required by fingerprint module for provenance self-attestation
          # during pki status output after hypervisor CA import.
          path = [ pkgs.git ];

          unitConfig = {
            ConditionPathExists = toString cfg.hypervisorCaPath;
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            Environment = [
              "PYTHONPATH=/opt/konductor/src/src"
            ];
            ExecStart = pkgs.writeShellScript "import-hypervisor-pki" ''
              set -euo pipefail

              echo "Importing hypervisor CA via python3 -m pki hypervisor"

              ${pythonPki} -m pki hypervisor \
                --ca "${toString cfg.hypervisorCaPath}" \
                ${lib.optionalString (
                  cfg.hypervisorKeyPath != null
                ) "--key \"${toString cfg.hypervisorKeyPath}\""}

              echo "Hypervisor CA import complete"

              # Output status to serial console for build attestation
              ${pythonPki} -m pki status | tee /dev/ttyS0 2>/dev/null || true
            '';
          };
        };

        # =====================================================================
        # CA Bundle Generation
        # =====================================================================
        # Creates combined trust bundle from all available CAs.
        # Runs after VM and hypervisor CA services.
        konductor-pki-bundle = {
          description = "Generate Konductor CA bundle";
          after = [
            "konductor-pki-vm.service"
            "konductor-pki-signed.service"
          ]
          ++ lib.optional (cfg.hypervisorCaPath != null) "konductor-pki-hypervisor.service";
          wantedBy = [ "multi-user.target" ];

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            Environment = [
              "PYTHONPATH=/opt/konductor/src/src"
            ];
            ExecStart = pkgs.writeShellScript "generate-ca-bundle" ''
              set -euo pipefail

              echo "Generating Konductor CA bundle via python3 -m pki bundle"

              ${pythonPki} -m pki bundle

              echo "CA bundle generation complete"
            '';
          };
        };

        # =====================================================================
        # System Trust Installation
        # =====================================================================
        # Installs hypervisor CA to system trust store for Docker, Git, etc.
        # Runs after bundle generation to ensure trust bundle is ready.
        konductor-pki-trust = {
          description = "Install Konductor CA to system trust store";
          after = [ "konductor-pki-bundle.service" ];
          wants = [ "konductor-pki-bundle.service" ];
          wantedBy = [ "multi-user.target" ];

          # openssl: Python pki trust module shells out to openssl for
          # certificate chain verification after installing to system trust.
          # git: required by fingerprint module for provenance self-attestation.
          path = with pkgs; [
            openssl
            git
          ];

          unitConfig = {
            # Only run if hypervisor CA exists (KubeVirt VMs with mounted CA)
            # Build VMs don't have hypervisor CA, so this service is skipped
            ConditionPathExists = "/etc/konductor/pki/hypervisor/ca.crt";
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            Environment = [
              "PYTHONPATH=/opt/konductor/src/src"
            ];
            ExecStart = pkgs.writeShellScript "install-system-trust" ''
              set -euo pipefail

              echo "Installing hypervisor CA to system trust via python3 -m pki trust"

              ${pythonPki} -m pki trust

              echo "System trust installation complete"
            '';
          };
        };

        # =====================================================================
        # PKI Refresh Service
        # =====================================================================
        # Triggered by path watcher when /mnt/pki certificates change.
        # Regenerates all PKI and reloads dependent services.
        konductor-pki-refresh = {
          description = "Refresh Konductor PKI after certificate rotation";

          serviceConfig = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "refresh-pki" ''
              set -euo pipefail

              echo "=========================================="
              echo "PKI Refresh: Certificate rotation detected"
              echo "=========================================="

              # Re-import hypervisor CA
              echo "→ Restarting konductor-pki-hypervisor.service"
              systemctl restart konductor-pki-hypervisor.service || true

              # Re-sign wildcard cert
              echo "→ Restarting konductor-pki-signed.service"
              systemctl restart konductor-pki-signed.service || true

              # Rebuild trust bundle
              echo "→ Restarting konductor-pki-bundle.service"
              systemctl restart konductor-pki-bundle.service || true

              # Re-install system trust
              echo "→ Restarting konductor-pki-trust.service"
              systemctl restart konductor-pki-trust.service || true

              # Reload services using certificates
              echo "→ Reloading Docker daemon"
              systemctl reload-or-restart docker.service || true

              # The per-user templates define no ExecReload, so
              # reload-or-restart restarts each instance, and the restart
              # reruns the certificate selection in ExecStartPre.
              echo "→ Restarting user services"
              systemctl reload-or-restart 'konductor-vscode@*.service' || true
              systemctl reload-or-restart 'konductor-tuios@*.service' || true

              echo "=========================================="
              echo "PKI Refresh complete"
              echo "=========================================="
            '';
            StandardOutput = "journal";
            StandardError = "journal";
          };
        };
      };
    };
  };
}
