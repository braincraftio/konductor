---
name: qcow2
description: >-
  Konductor QCOW2 image builds and NixOS VM provisioning. Use for src/qcow2/, disk image builds,
  cloud-init, systemd user services, skel provisioning, and VM open-sesame integration.
---

# Konductor QCOW2

`src/qcow2/default.nix` builds the konductor NixOS disk image (native nixpkgs image building, no
nixos-generators). It boots as a KubeVirt VMI and serves built-in users (kc2, kc2admin, runner) plus
cloud-init dynamic users.

## Provisioning model (the hard-won parts)

- **Built-in users** get home dirs provisioned at build time by home-manager.
- **Cloud-init dynamic users** do NOT get `useradd --copy-skel` on NixOS. `/etc/skel` must contain
  REAL files, not nix-store symlinks — symlinks copy as-is and leave home pointing at read-only
  store paths (EACCES on first `~/.config` write). `skelPackage` is a `runCommand` derivation
  writing real files via `passAsFile`.
- Home-dir population + chown happens in **cloud-init runcmd at boot**, not profile.d (profile.d
  runs at interactive login — too late for systemd user services that start at boot via linger).
- systemd user services need their `ReadWritePaths` target dirs to exist BEFORE the mount namespace
  is set up. `ExecStartPre` can't create them — it runs inside the namespace. The open-sesame units
  carry no mount or network namespace setting; `services.open-sesame.userDaemons` creates their
  directories with `systemd.user.tmpfiles.rules` (0700) for every user.
- **Open Sesame** comes from its own NixOS module (`services.open-sesame`): the package's shipped
  user units, enabled for built-in and cloud-init users alike. The image defines no open-sesame unit
  of its own. The storage helper is on by default and holds each account's audit history; the
  package grants an account's own enrollment by default, so the image sets no polkit rule.

## Common failures

- **EACCES on ~~/.config/~~/.cache** — skel shipped symlinks instead of real files.
- **exit 226/NAMESPACE** — `ReadWritePaths` dir missing at namespace setup.
- **exit 203/EXEC** — a unit names a binary the package does not ship. The open-sesame binaries are
  `sesame` and `sesame-daemon-*`; use the package's units, which name them.
- **"Service has no ExecStart="** — `systemd.user.services.<name>.wantedBy` alone generates an empty
  unit shadowing the package's. Enable a package unit with a `systemd.user.units.<name>` entry of
  empty text and `wantedBy`, as the open-sesame module does.
- **UID conflict on deploy** — build host user leaked into the sealed image. Build cloud-init must
  use the declarative NixOS user (kc2admin), never create `$USER`.

## Workflow

1. Build via the runme pipeline (`docs/ci/build.md`), not ad-hoc nix-build.
2. After image changes touching users/services, verify on a live VM: user tmpfiles create the dirs →
   namespace setup succeeds → services active
   (`systemctl --user status open-sesame-headless.target`).
3. Image cleaning (`_img-clean`) cannot undo declarative NixOS state — fix the source (cloud-init /
   nix config), not the sealed image.

## Conventions

- Delegate service definitions to upstream packages where possible; NixOS only enables (`wantedBy`).
- TLS trust: prefer mounted hypervisor CA (`/mnt/pki/ca.crt`) when present.
