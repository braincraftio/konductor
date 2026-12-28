## [1.15.0](https://github.com/braincraftio/konductor/compare/v1.14.0...v1.15.0) (2026-12-28)

### Features

* **ci:** build through shared runme tasks and adopt the integration model ([27c5235](https://github.com/braincraftio/konductor/commit/27c5235f0ac3bc9cfccbd6e6d33417daffe5c5bb))
* **harness:** deliver the tuios integration to opencode and declare it to tuios ([d35d071](https://github.com/braincraftio/konductor/commit/d35d07174836ccff388c89aef8a9a8965ada7bb5))
* **nix:** export both rtk editions and build them for the cache ([b87f36d](https://github.com/braincraftio/konductor/commit/b87f36d6044e1b443b07dd32a7e925b7604591b7))
* **nixpkgs:** build from the sesameos/nixpkgs nightly fork ([1f5f714](https://github.com/braincraftio/konductor/commit/1f5f7147ed81f58314645208fcd426da273787b4)), closes [.#update-artifacts](https://github.com/braincraftio/./issues/update-artifacts)

### Bug Fixes

* **home-manager:** take over a registered opencode server at unit start ([a4b908f](https://github.com/braincraftio/konductor/commit/a4b908ffdbc76d1c44413c9e69818d0aeeb623cb))
* **nix:** take python packages and darwin lldb from the public caches ([de13463](https://github.com/braincraftio/konductor/commit/de1346326080707924400603b4695471b94f8f66))
* **nix:** update the nixpkgs fork for lldb and fastmcp on aarch64-darwin ([e1a8687](https://github.com/braincraftio/konductor/commit/e1a8687e00d25716e89897b15b89b6863d81a295))
* **nix:** update the nixpkgs fork to build on aarch64-darwin ([5ab0b47](https://github.com/braincraftio/konductor/commit/5ab0b471f4ccf4bc8cce28de2a0fd2f5509d587f))

### CI/CD

* **commitlint:** skip commits signed off by dependabot ([df747d5](https://github.com/braincraftio/konductor/commit/df747d5cb7df62c9d7032d519e1cbbf03f2986de))
* **nix:** free disk space on the macos runner before building ([c988096](https://github.com/braincraftio/konductor/commit/c988096ca61216acd52b31e1a4fee3d4d49efce3))
* **nix:** report every failing flake check in one run ([8be11f4](https://github.com/braincraftio/konductor/commit/8be11f4f2b0d3a3601e4aa5d67bb1456d5f82d02))

## [1.14.0](https://github.com/braincraftio/konductor/compare/v1.13.1...v1.14.0) (2026-12-26)

### Features

* **claude-code:** default to opus 5.6 and add the newest models ([dbf64ca](https://github.com/braincraftio/konductor/commit/dbf64ca3884f6aeaaac217e4ab868514535f1648))
* **harness:** add tree-repo and tree-workspace skills and maintain harness instructions ([39e0e61](https://github.com/braincraftio/konductor/commit/39e0e61468b65465f026963d4fe961cf2c26e5c3))

## [1.13.1](https://github.com/braincraftio/konductor/compare/v1.13.0...v1.13.1) (2026-12-21)

### Bug Fixes

* **qcow2:** update open-sesame to v1.29.3 ([c8a1ed8](https://github.com/braincraftio/konductor/commit/c8a1ed8e5d4d4620cb3efcb63e844144f3952b3f))

### Build

* **nix:** update the nixpkgs fork to opencode 2.6.6 ([2461241](https://github.com/braincraftio/konductor/commit/24612416543b967dcea82e7d760a27cd6451b110))

## [1.13.0](https://github.com/braincraftio/konductor/compare/v1.12.0...v1.13.0) (2026-12-20)

### Features

* **home-manager:** add the opencode background service option ([506fb5e](https://github.com/braincraftio/konductor/commit/506fb5e0a2a9a12fee17bfcf7cd92b1f1de33168))

### Bug Fixes

* **ansible:** add the httpx http2 extra to the ansible environment ([730404e](https://github.com/braincraftio/konductor/commit/730404e76575f31e4ed53d0c2f894ed927dddfa4))

### Refactoring

* **ansible:** consume nixpkgs mitogen instead of a local build ([93bcf48](https://github.com/braincraftio/konductor/commit/93bcf4888f88de9b8d831bd11aab1436980e59af))

## [1.12.0](https://github.com/braincraftio/konductor/compare/v1.11.1...v1.12.0) (2026-12-19)

### Features

* **claude-code:** declare harness tunables from nix with a 1m compaction window ([68aa230](https://github.com/braincraftio/konductor/commit/68aa2307ec2141f093c84075bd15d33dac223409))

## [1.11.1](https://github.com/braincraftio/konductor/compare/v1.11.0...v1.11.1) (2026-12-18)

### Bug Fixes

* **helix:** report an early editor exit in the plugin check ([87602b8](https://github.com/braincraftio/konductor/commit/87602b89a9d8031df61a1663ee7fc446c3ca3fbc))
* **helix:** stop a mouse-wheel flood from livelocking steelix ([ffaec24](https://github.com/braincraftio/konductor/commit/ffaec2416be399df6880f237d7247e13c6af74f6))
* **lint:** lint root docker files and resolve their hadolint findings ([3a684f9](https://github.com/braincraftio/konductor/commit/3a684f9b98fb05959aff41aa84641769dd48ac4c))
* **taplo:** validate starship.toml against a hash-pinned schema ([3e6773f](https://github.com/braincraftio/konductor/commit/3e6773f1ddfccaf23ecdc5c5087ec18eeedd7002))

## [1.11.0](https://github.com/braincraftio/konductor/compare/v1.10.0...v1.11.0) (2026-12-17)

### ⚠ BREAKING CHANGES

* nvim, vi and vim are gone and EDITOR is hx. The
programs.neovim, programs.ttyd and programs.ghostty-web exports,
packages.trzsz, checks.nvim and the nixvim input are removed.
services.toml no longer accepts ttyd, restty or ghostty services or the
[ttyd] table; tuios-web on base port 11000 is the web terminal.
* **tuios:** the tmux binary, its konductor config and
KONDUCTOR_TMUX_CONF/KONDUCTOR_TMUX_KEYS are removed. [ttyd].session_mode
accepts shared and none; grouped is rejected and the default is shared.

### Features

* **flake:** lock open-sesame v1.29.2 and add jujutsu ([5839f59](https://github.com/braincraftio/konductor/commit/5839f5983cb52713e5a2e6b2f3fb9688a5b90c26)), closes [#11](https://github.com/braincraftio/konductor/issues/11)
* **harness:** ship rex's agent skill and claude code hooks ([6d236f5](https://github.com/braincraftio/konductor/commit/6d236f5890550280d6e1ee043b0f7233a8f4c5b7))
* **helix:** cycle buffers with shift-h, shift-l, [b and ]b ([795cc15](https://github.com/braincraftio/konductor/commit/795cc15f6e82352a0fd2be5b7fa678aa4ab79fad))
* **helix:** drive rex from helix through the rex-hx cog ([2e9ef93](https://github.com/braincraftio/konductor/commit/2e9ef93affa5c96eef91b2ff07f3c0f664b6c8b1))
* **helix:** move across helix splits and tuios panes with ctrl-hjkl ([4e8279c](https://github.com/braincraftio/konductor/commit/4e8279cc20efc287482ef6365583e64571d4e7ab))
* **helix:** replace helix-file-watcher with nova-helix-file-watcher ([2ebbc7c](https://github.com/braincraftio/konductor/commit/2ebbc7c1e9d7a4cac86f5553cce060b02f813e77)), closes [#t](https://github.com/braincraftio/konductor/issues/t)
* **qcow2:** enable open-sesame through its nixos module ([5859e42](https://github.com/braincraftio/konductor/commit/5859e421389aac3abadd15e46c4c98d4ebf22533))
* replace neovim with helix, serve web terminals from tuios-web, add rex ([6e6ecd9](https://github.com/braincraftio/konductor/commit/6e6ecd92c4858c5fb192cc81dc040af10ca8cef3))
* **rex:** load rex-hx in rex through a layered config, swap panes from helix ([71d646d](https://github.com/braincraftio/konductor/commit/71d646d2679d91d2c4229f63e595d3390e412c6e))
* **tuios:** consume the sesameos tuios flake and render its claude code integration ([ed6c112](https://github.com/braincraftio/konductor/commit/ed6c112b9b32a86f2537031a98de044c7fd7313f))
* **tuios:** replace tmux with tuios across shells, images and harness ([732413d](https://github.com/braincraftio/konductor/commit/732413d0cfe5a4fb440b001fa7dc9c3eba2f199f))

### Bug Fixes

* **ansible:** consume the binary-cached ansible-core and ansible-lint ([dad1c73](https://github.com/braincraftio/konductor/commit/dad1c73d9b87910d3b7d6ef48b20985fb44223fd))
* **atuin:** derive the 18.24.5 pin from the nixpkgs derivation ([4daab2a](https://github.com/braincraftio/konductor/commit/4daab2a5796d3ed27f6559577ed6f7edeb962648))
* **cspell:** add NOSYSBASHRC and unsandboxed to project words ([71954df](https://github.com/braincraftio/konductor/commit/71954df268a56de309b58bd71e5c29ec29c38346))
* **flakehub-push:** supply pkg-config and zstd to the build ([fe6a6da](https://github.com/braincraftio/konductor/commit/fe6a6da073223646cc8511b873cc8c706ed86c45))
* **helix:** build steelix and native cogs against sesameos/steel 0a4cd34 ([2fe8874](https://github.com/braincraftio/konductor/commit/2fe8874e1925d1302b455002deb4f9c2def74e2d))
* **helix:** close the pty master before reaping the editor ([86fdc60](https://github.com/braincraftio/konductor/commit/86fdc609b469faa6f5c3a2a0a062f29f629609a7))
* **helix:** pass the darwin plugin check and the hx install step ([34d4e71](https://github.com/braincraftio/konductor/commit/34d4e71d2e04fc5f777e6e5fdf660a0665af9a72))
* **lint:** pass docker, css and spell gates on current tools ([acd21ea](https://github.com/braincraftio/konductor/commit/acd21ea57b2aecf5a3021e7a1804d99da15654f7))
* **opencode:** give harness file paths a store context ([31f4494](https://github.com/braincraftio/konductor/commit/31f44942a027f5fa2159b2963d1868dfe4779a70))
* **overlays:** remove darwin direnv, lld and pipx overrides ([0838ad1](https://github.com/braincraftio/konductor/commit/0838ad1aba9ceab69ddfd863876635a53867a2b4))
* **shfmt:** honor project EditorConfig settings ([9189edc](https://github.com/braincraftio/konductor/commit/9189edc0207fd1f720043c836c1b9e7bd9e8a793))
* **site:** left-align the versions.nix block on the specs page ([11552ad](https://github.com/braincraftio/konductor/commit/11552ad793b9edd2a2c72112161f4fba1b7841b6))
* **steel:** hold steel at 0.8.2 ([98f209d](https://github.com/braincraftio/konductor/commit/98f209d423a6b3e59567cb653c3d9bdad0edf193))
* **steel:** substitute the hydra-built aarch64-linux steel, not a rebuild ([bcd25ab](https://github.com/braincraftio/konductor/commit/bcd25abc75d43f8deae3482475dc47a6feafa008))
* **terminal-browser:** unpack darwin releases with bsdtar, bump to 0.19.0 ([da3ae7c](https://github.com/braincraftio/konductor/commit/da3ae7cf51a1902d598c304ed176465a9e72199d))
* **tree:** list tracked paths that only git ignore sources match ([9c0b302](https://github.com/braincraftio/konductor/commit/9c0b3027616132adb3c85e02a447338352059a70))

### CI/CD

* **hooks:** run commitlint with --strict in the commit-msg hook ([d0aa838](https://github.com/braincraftio/konductor/commit/d0aa838f0bef97a7b7d7a6425cf3d2b0a3ce9ee9))
* **nix:** add swap on every linux runner ([e521180](https://github.com/braincraftio/konductor/commit/e5211805de69c8a5507613d81ae5f0d35e40f8ee))
* **nix:** stop building the removed trzsz package ([fdf7573](https://github.com/braincraftio/konductor/commit/fdf75739aaa753f852f9bed1c2904d6c61b848ae))

## [1.10.0](https://github.com/braincraftio/konductor/compare/v1.9.0...v1.10.0) (2026-11-24)

### ⚠ BREAKING CHANGES

* **harness:** the repository root no longer contains
.claude-plugin/marketplace.json. Marketplace consumers use the built
output from nix build .#claude-plugins.

### Features

* **harness:** integrate atuin and opt-in rtk with client-local pane navigation ([0a1b7bb](https://github.com/braincraftio/konductor/commit/0a1b7bb6186b8c0135fd15572c24d4f9e2f8fa82))
* **harness:** integrate atuin and opt-in rtk with client-local pane navigation ([0821101](https://github.com/braincraftio/konductor/commit/0821101dd92584413a5dccfca18734fbeb47be85))
* **harness:** share one skill catalog across harness adapters ([c4a7935](https://github.com/braincraftio/konductor/commit/c4a793511b592b45103e24dd9a1fee9d8de60773))
* **lint:** gate ci through shared runme tasks and sync versioned docs ([f5d5b60](https://github.com/braincraftio/konductor/commit/f5d5b600867c464e0ed9cfbc73ad59e82efde23d))
* **modules:** add konductor.atuin.sync options for cross-device sync ([64ad7cb](https://github.com/braincraftio/konductor/commit/64ad7cbc29f4344b4c6cd77a6edb1282630ec48a))
* **modules:** add konductor.rtk.posthook.enable option ([e811ff9](https://github.com/braincraftio/konductor/commit/e811ff9c73ec136874f38cfbd6a11f710db12539))
* **neovim:** integrate authenticated opencode pane navigation ([2b7eaf2](https://github.com/braincraftio/konductor/commit/2b7eaf2fb1af1044155a4fd478a1e688a42a7219))
* **opencode:** ship native v2 config and hermetic runtime ([843971e](https://github.com/braincraftio/konductor/commit/843971e9e210e6331eb1e075ee3289a658d5704e))
* **opencode:** support custom packages in harness modules and shells ([ae0c222](https://github.com/braincraftio/konductor/commit/ae0c22249cd9244b931a243a38b4dc8ddec88d6f))
* **rust:** integrate shared guidance, tooling, and project templates ([b566f76](https://github.com/braincraftio/konductor/commit/b566f76143b2f71eef9dae73dfe1df492de8cbbe))
* **tmux:** forward navigation keys to admitted opencode panes ([7a405e4](https://github.com/braincraftio/konductor/commit/7a405e461953637c896188050ba8f56e946935c6))
* **tree:** replace eza wrapper with a repository renderer in rust ([0ac83af](https://github.com/braincraftio/konductor/commit/0ac83afe4f7e37286466a53ed3ccd86aef969036))

### Bug Fixes

* **atuin:** update atomics and constrain package tests ([6f42957](https://github.com/braincraftio/konductor/commit/6f429573af86f7c2665f0e389ce21fb62882fd55))
* **claude-code:** make concurrent configuration seeding safe ([bbfcb62](https://github.com/braincraftio/konductor/commit/bbfcb625ddcf99cd622afe9b9de84bbba0b197e2))
* **lint:** make stylelint and cspell hermetic and give aarch64 biome swap ([7a92d74](https://github.com/braincraftio/konductor/commit/7a92d748463cb8c1d28b3005a680872f00df0bb7))
* **neovim:** send gated navigation messages and validate capability ([e79264a](https://github.com/braincraftio/konductor/commit/e79264a2f193d62012177f0856d4802a51050eee))
* **qcow2:** remove obsolete systemd initrd option ([0f64e37](https://github.com/braincraftio/konductor/commit/0f64e37ab8b18982806455dc1034b3202894369a))
* **tree:** report unused .tree.toml patterns only within the listed root ([4836209](https://github.com/braincraftio/konductor/commit/4836209343463c86d4cdb60229b13a5eacda5398))

### Documentation

* **atuin:** mark overlay transitional until nixpkgs ships 18.24.5 ([78dd137](https://github.com/braincraftio/konductor/commit/78dd1371c5fdf721f5012a7a1a0308c77a4c4249))

### Build

* **deps:** use nixpkgs opencode and update atuin ([5784512](https://github.com/braincraftio/konductor/commit/5784512d3cd683e15c9567fc942603192fa0ef2d))

### CI/CD

* build aarch64-linux in a separate best-effort workflow ([2570bdf](https://github.com/braincraftio/konductor/commit/2570bdfb59122dd22ec4aba3283924b4ceeba06e))
* **nix:** build atuin in a separate step before flake checks ([f5d9e47](https://github.com/braincraftio/konductor/commit/f5d9e4751575b4ac6cb867787ff0544d0f91ded8))
* **nix:** document removal condition for the atuin build step ([a8613cc](https://github.com/braincraftio/konductor/commit/a8613cc7c9de62084475985c51ea4ef288c760e4))
* **nix:** make aarch64-linux builds non-release-blocking ([b095982](https://github.com/braincraftio/konductor/commit/b0959822ab379d41c9ba031d32c0cc364f1a7be0))
* **release:** make flakehub publication opt-in via repository variable ([426c353](https://github.com/braincraftio/konductor/commit/426c35368fd4ced844384a323d47fc313352a8c6))

## [1.9.0](https://github.com/braincraftio/konductor/compare/v1.8.1...v1.9.0) (2026-10-20)

### Features

* **modules:** add konductor.claude-code.settings override option ([bb54312](https://github.com/braincraftio/konductor/commit/bb5431204a8c149b13ccd15b5e0d722442903dd2))

### Bug Fixes

* **atuin:** skip bash-preexec e2e_pty variants that lack atuin on PATH ([ad7d3cc](https://github.com/braincraftio/konductor/commit/ad7d3cc163e652b325a9627b787ce1a1e64ae2d9))
* **atuin:** skip e2e_ai_resume_picker PTY tests that fail in sandbox ([db8d53b](https://github.com/braincraftio/konductor/commit/db8d53b22746b0d7b5546f09ed0dc0b5514bb73b))
* **atuin:** skip e2e_capture filtered_commands_leave_no_captured_output tests ([98d3499](https://github.com/braincraftio/konductor/commit/98d34991e8cdd37415b16fb3650a3be0b9f1d1a5))
* **atuin:** skip failing e2e_ai_sessions tests during check phase ([62147a1](https://github.com/braincraftio/konductor/commit/62147a1d564ba828e55c51d69ca840c680126491))
* **atuin:** skip timing-sensitive concurrency test ([232e30f](https://github.com/braincraftio/konductor/commit/232e30f9b2fe2f28e62d5b18d4cc4ea81d95cbaf))

### CI/CD

* **release:** make flakehub publication opt-in via repository variable ([#4](https://github.com/braincraftio/konductor/issues/4)) ([7b09909](https://github.com/braincraftio/konductor/commit/7b0990977db274face750db4a9196c5508e325da))

## [1.8.1](https://github.com/braincraftio/konductor/compare/v1.8.0...v1.8.1) (2026-10-18)

### Bug Fixes

* **lint:** run detect-secrets without network verification everywhere ([1b77776](https://github.com/braincraftio/konductor/commit/1b77776b1f8ef371dd20cfe8ee4cabc0957f4952))
* **runme:** run task shells without user rc files ([f2d752f](https://github.com/braincraftio/konductor/commit/f2d752f27512bff761d6ee94c2c20892193148eb))

### CI/CD

* **deps:** bump actions/upload-artifact ([#2](https://github.com/braincraftio/konductor/issues/2)) ([341b75e](https://github.com/braincraftio/konductor/commit/341b75eb48a8d2e24c6e7d0390179bbd43974c9c))
* **update:** schedule runme update and open a pull request with the result ([eeda764](https://github.com/braincraftio/konductor/commit/eeda764d8c8642b61ac55a1a417e545ff363cdbb)), closes [.#ci](https://github.com/braincraftio/./issues/ci) [.#ci](https://github.com/braincraftio/./issues/ci)

## [1.8.0](https://github.com/braincraftio/konductor/compare/v1.7.0...v1.8.0) (2026-10-18)

### Features

* **update:** automate release-record maintenance and pin flakehub-push ([94a180d](https://github.com/braincraftio/konductor/commit/94a180daf08f1d645fb080420f0452d92fbc678d)), closes [.#update-artifacts](https://github.com/braincraftio/./issues/update-artifacts) [.#update-prettier-astro-lock](https://github.com/braincraftio/./issues/update-prettier-astro-lock) [.#flakehub-push](https://github.com/braincraftio/./issues/flakehub-push)

## [1.7.0](https://github.com/braincraftio/konductor/compare/v1.6.0...v1.7.0) (2026-10-17)

### ⚠ BREAKING CHANGES

* versions.nix languages.*.version holds the series
("3.13" not "313"), display fields are removed, and kubernetes.k0s.attr
is replaced by kubernetes.k0s.version; consumers select packages via
pkgs.konductor.*.
* consumers importing konductor.homeManagerModules.default
must import konductor.homeModules.default.

### Features

* hermetic lint/format toolchain with treefmt as single formatter owner ([206ca7a](https://github.com/braincraftio/konductor/commit/206ca7a9d07832ff5d4ef0f771256fd0ce926903))

### Bug Fixes

* **ci:** call setup-nix directly so cachix-action post step gets inputs ([5ccbda9](https://github.com/braincraftio/konductor/commit/5ccbda9c5b53f63b16b5ef43508bb2e33fc0b80a))

### Refactoring

* consolidate forgejo runner, derive package attrs from versions ([c37356e](https://github.com/braincraftio/konductor/commit/c37356e72c9e3885e9e8450ce974e11c9cb69825))

## [1.6.0](https://github.com/braincraftio/konductor/compare/v1.5.0...v1.6.0) (2026-09-23)

### Features

* **claude-code:** add Opus 5.5 to available models roster ([48d88b7](https://github.com/braincraftio/konductor/commit/48d88b77b60e7ccfdd8680a2e962bb93180dfd9e))

## [1.5.0](https://github.com/braincraftio/konductor/compare/v1.4.2...v1.5.0) (2026-09-20)

### Features

* **deps:** opencode v2 via usrbinkat/opencode overlay ([d6da03e](https://github.com/braincraftio/konductor/commit/d6da03e0498a89a1cf555a4ff7ce89f92e76cac3))
* **devshells:** add passthru.withExtraPython for downstream Python extension ([760acab](https://github.com/braincraftio/konductor/commit/760acab8d6102f79fcfc982f917b58cdcdc7df02))

### Bug Fixes

* **deps:** home-manager and nixvim track master to match nixpkgs fork ([fa0e16d](https://github.com/braincraftio/konductor/commit/fa0e16d03579d05d9b4c3da5ba18bee45c2f1c2b))
* **deps:** nixvim and nixpkgs-unstable follow nixpkgs fork ([8e5aed2](https://github.com/braincraftio/konductor/commit/8e5aed2eacf5b66da443bce33ae1894cd77a4771))
* **neovim:** remove copilot-lua, restore nixvim nixpkgs follows ([dd483ca](https://github.com/braincraftio/konductor/commit/dd483ca7481c5207bc038229891409ee785c0edc))
* **neovim:** remove opencode-nvim v1 plugin and all references ([528ac31](https://github.com/braincraftio/konductor/commit/528ac31f4be5e91cb63d1966c7fa60515cf2df0a))
* **nixvim:** drop flake-parts follows to suppress nixpkgs.source warning ([9e40ed0](https://github.com/braincraftio/konductor/commit/9e40ed09123c84c82681b73fcbe1766e5bf986d5))
* **nixvim:** set nixpkgs.source, update flake.lock for follows ([14b0023](https://github.com/braincraftio/konductor/commit/14b0023ee67b5f704a826dbeb7caa714fbbad029))
* **qcow2:** nodejs_20 -> nodejs_22, Node 20 EOL removed from nixpkgs ([ce7c80f](https://github.com/braincraftio/konductor/commit/ce7c80fed8c842eef29e0dd30ba98e48476823c9))
* **versions:** go 1.25 -> 1.26, 1.25 removed from nixpkgs ([31bf936](https://github.com/braincraftio/konductor/commit/31bf9367b7cd9a6e9919ce4226e1cb728693c684))

## [1.4.2](https://github.com/braincraftio/konductor/compare/v1.4.1...v1.4.2) (2026-09-06)

### Bug Fixes

* **opencode:** OPENCODE_CONFIG file path replaces inline JSON, native shell files ([d16880a](https://github.com/braincraftio/konductor/commit/d16880ad9f152cc5d9e895be2ea2a11fa405206a))

### Refactoring

* **home-manager:** migrate shell config to programs.bash ([dcf38e4](https://github.com/braincraftio/konductor/commit/dcf38e4e6a818c6461d0e36c0b5841258eb3f929))
* **home-manager:** migrate shell config to programs.bash ([b2d43c6](https://github.com/braincraftio/konductor/commit/b2d43c67e7512ab13a99ec4b87241c3e49bfe6a0))

## [1.4.1](https://github.com/braincraftio/konductor/compare/v1.4.0...v1.4.1) (2026-09-06)

### Bug Fixes

* **home-manager:** wire opencode env vars into sessionVariables ([08dacd1](https://github.com/braincraftio/konductor/commit/08dacd1c78e47413de2cea6137d389a9188be2e5))

## [1.4.0](https://github.com/braincraftio/konductor/compare/v1.3.0...v1.4.0) (2026-09-06)

### Features

* **opencode:** hermetic OpenCode harness via env var injection ([be4ddfb](https://github.com/braincraftio/konductor/commit/be4ddfb58fcc1a7498511ce0233e8df803199b31))

### Bug Fixes

* **opencode:** v1 permission schema, nixd LSP key, inline commit command ([16b6bbd](https://github.com/braincraftio/konductor/commit/16b6bbdccd88678679cc4c2bcbdad323de1615c1))

## [1.3.0](https://github.com/braincraftio/konductor/compare/v1.2.1...v1.3.0) (2026-09-06)

### Features

* **claude-code:** add deepwiki RAG query engineering skill to konductor-practitioner ([acfa58e](https://github.com/braincraftio/konductor/commit/acfa58e2aca572f4543491f5e20a55c0eb49f1f6))

## [1.2.1](https://github.com/braincraftio/konductor/compare/v1.2.0...v1.2.1) (2026-08-31)

### Bug Fixes

* **www:** CI=true for pnpm install, approve-builds, .npmrc confirm-modules-purge ([3e48c31](https://github.com/braincraftio/konductor/commit/3e48c314a1a7ac48854ee845575b7a35eb2d5e21))

## [1.2.0](https://github.com/braincraftio/konductor/compare/v1.1.1...v1.2.0) (2026-08-31)

### Features

* add terminal-browser package, skill integration, BROWSER env var ([80f1c76](https://github.com/braincraftio/konductor/commit/80f1c7674674ac0a3811cf4f0ab333d04369bb50))
* **www:** derive all version data from src/lib/versions.nix SSOT ([19ef488](https://github.com/braincraftio/konductor/commit/19ef488978b319f44d66f07f6de4680497638758)), closes [.#versions-json](https://github.com/braincraftio/./issues/versions-json) [.#versions-json](https://github.com/braincraftio/./issues/versions-json) [.#versions-json](https://github.com/braincraftio/./issues/versions-json)

### Bug Fixes

* **www:** eliminate dark mode flash with shared palette anti-flash CSS ([c9e5c43](https://github.com/braincraftio/konductor/commit/c9e5c43a2087e9a89fec3d7c3195357483257de9))

## [1.1.1](https://github.com/braincraftio/konductor/compare/v1.1.0...v1.1.1) (2026-08-31)

### Bug Fixes

* **ci:** disable GitHub Actions nix cache, use cachix only ([af51370](https://github.com/braincraftio/konductor/commit/af5137060df5150593041bd5f979fa25a602dc97))
* drop x86_64-darwin support, nixpkgs-unstable 26.11 removed it ([fe18582](https://github.com/braincraftio/konductor/commit/fe185827e58d3b8316cd49a93b5d3c4a7aee5527))

## [1.1.0](https://github.com/braincraftio/konductor/compare/v1.0.0...v1.1.0) (2026-08-31)

### Features

* **ci:** add multi-platform CI matrix and frontend devshell build ([900faa3](https://github.com/braincraftio/konductor/commit/900faa3ab56d40138bfbf63a9d34a942d84282e0))
* trigger v1.1.0 release to validate CI-gated release workflow ([0d737a6](https://github.com/braincraftio/konductor/commit/0d737a6d24ee975489e978f1a4054143f8ffbcfe))

### Bug Fixes

* **ci:** gate release on CI success, cachix push only after release ([cbb3301](https://github.com/braincraftio/konductor/commit/cbb3301d341fa2fdcd8264e189aaea117320ecfb))

## 1.0.0 (2026-08-31)

### Features

* add konductor nix flake ([cdee33b](https://github.com/braincraftio/konductor/commit/cdee33b6bd7213e3290a69f92f7f753add36c73d))
* add mise, tmuxp, and lefthook root configs ([6f68b9f](https://github.com/braincraftio/konductor/commit/6f68b9fdff6278573b798ded2720e4cba368dac1))
* **ai:** add codex and github-copilot-cli ([a3f58c6](https://github.com/braincraftio/konductor/commit/a3f58c627d4dbf4096e93241f2d5e2f3753a79e6))
* **aliases:** enhance tree alias with icons, sorting, and ignore patterns ([82310e1](https://github.com/braincraftio/konductor/commit/82310e10e20a8158e123d89d9c296edba18d288b))
* always show username@hostname in starship prompt for multi-host awareness ([aa5571e](https://github.com/braincraftio/konductor/commit/aa5571e25db2142c68e2b053c781b92b94e2c302))
* **ansible:** add kubernetes python library to ansible-core closure ([99ec8db](https://github.com/braincraftio/konductor/commit/99ec8db9c19687b33cc0f5c593d0192842ef56e8))
* **ansible:** add mitogen 0.3.50 acceleration and serverscom.mitogen collection ([71faba4](https://github.com/braincraftio/konductor/commit/71faba4785785ad073495ebd80e5a70ebfa45c9c))
* **ansible:** ship hermetic ansible-lint with the ansible category ([8a473d3](https://github.com/braincraftio/konductor/commit/8a473d3e4a27f68a73e24b1daa9c4454f893aa27))
* **build:** add nix flake metadata and outputs to preflight attestation ([81a7ba0](https://github.com/braincraftio/konductor/commit/81a7ba06652a0cda0b45e571732f652d39bc574c))
* **build:** regenerate PKI certs after provenance for X.509 attestation ([f8cd57f](https://github.com/braincraftio/konductor/commit/f8cd57f732e5aa6d0da6032df34975db4f7937a3))
* **ci:** add comprehensive env audit to validate workflow ([01ddbb8](https://github.com/braincraftio/konductor/commit/01ddbb80487c3ec2a4206c79809c8777f3802477))
* **ci:** add comprehensive environment validation workflow ([e7193f5](https://github.com/braincraftio/konductor/commit/e7193f5b27e907afdb8283d62d400e13a7470bfd))
* **ci:** add direnv integration for environment loading ([f4172af](https://github.com/braincraftio/konductor/commit/f4172afff0c08cf63bfaa7d6b626965c9ade39d5))
* **ci:** add Forgejo runner VM with automated deployment ([ecc8966](https://github.com/braincraftio/konductor/commit/ecc896667d660c0aa779ced5283a606af0203f17))
* **ci:** add Forgejo workflow for QCOW2 containerDisk build ([dbe625d](https://github.com/braincraftio/konductor/commit/dbe625dc651277236bafa7d6eadbda0547ad85f0))
* **ci:** build full and konductor devshells for cachix hydration ([d119ac2](https://github.com/braincraftio/konductor/commit/d119ac240f47be2d31dc6babd9b7d04a5267bf35))
* **ci:** reference WORKSPACE_TOKEN secret in all workflows ([f60b90a](https://github.com/braincraftio/konductor/commit/f60b90a5b7533a34348ee999d18e2c432d25e674))
* **ci:** replace 9p with virtiofs + add iothread/multi-queue virtio-blk ([bdfbb03](https://github.com/braincraftio/konductor/commit/bdfbb03eb6c96f39a208a023b8f1eeafa2d4629d))
* **ci:** runner provenance attestation, workflows, and Phase 8 enablement ([c666110](https://github.com/braincraftio/konductor/commit/c6661106c53057aa7e9302056d13d1ac9a56a1f1))
* **ci:** split pipeline into build + e2e/promote, fix k9→flake paths ([0f67759](https://github.com/braincraftio/konductor/commit/0f67759d74c3dc4f21d92ddc6e2828ddca418ea0))
* **claude-code:** add hermetic Claude Code harness with wrapped CLI and plugins ([92cfbdf](https://github.com/braincraftio/konductor/commit/92cfbdf328ef41b71f8de1f72e0beaea11b62e0f))
* **claude-code:** default to Opus 4.6 1M context and per-action approval prompts ([32e3bd6](https://github.com/braincraftio/konductor/commit/32e3bd6efdc05a92c273029cfd462c78c8e37249))
* **claude-code:** ship hermetic system prompt with CLI-flag > env > default precedence ([1e87893](https://github.com/braincraftio/konductor/commit/1e87893c86b2d085abe9529f525d46b816d08914))
* **claude:** add Claude Code ecosystem and MCP integration ([f4572a8](https://github.com/braincraftio/konductor/commit/f4572a8050ae7adf38fe436160abdd144364a929))
* **cli:** add gnugrep to cli packages ([0ae656b](https://github.com/braincraftio/konductor/commit/0ae656b6b873de852c01c357ea9f4e8e6084bb98))
* **cli:** add helm and move kubernetes tools to unstable ([5d1a0fa](https://github.com/braincraftio/konductor/commit/5d1a0fa2df1faf8a0c685490854675dae32f73ad))
* **cli:** add hubble and cilium-cli for network observability ([79b42fb](https://github.com/braincraftio/konductor/commit/79b42fb16856823bc7231a19f110f7a3d6e14888))
* **cli:** add kubernetes and IaC tooling ([1b1ef8b](https://github.com/braincraftio/konductor/commit/1b1ef8b79a4784d5d9a8b499acd1bad2fb7b045f))
* **cloud-init:** auto-mount 9p share to /workspace ([77ddeb6](https://github.com/braincraftio/konductor/commit/77ddeb6d675024f4284a7faff764b4f2691ddce1))
* **cloudinit:** add runcmd diagnostics and PKI attestation to serial console ([7c89390](https://github.com/braincraftio/konductor/commit/7c893900300df66182b661163ac587d989067e45))
* **config:** add Catppuccin Frappé theme for btop ([f0d27f2](https://github.com/braincraftio/konductor/commit/f0d27f2448309bfa746dede382719cabf15f3e61))
* **config:** add ff wrapper for hermetic fastfetch system enumeration ([0aeb8b4](https://github.com/braincraftio/konductor/commit/0aeb8b4b97820ecafd72056ee93ba9f6d1f5c900))
* **config:** add hermetic linter and formatter wrappers ([0280eec](https://github.com/braincraftio/konductor/commit/0280eec0b3b178f86f3b30ba0fede53b426411b9))
* **deploy:** add kubevirt kustomize deployment for konductor VM ([31f7a38](https://github.com/braincraftio/konductor/commit/31f7a38655cdd8f84aff48aaa09ca55e8f6f5f58))
* **devcontainer:** add systemd-based devcontainer with nix-daemon ([cdf149f](https://github.com/braincraftio/konductor/commit/cdf149f3a59dd24bb0f24f35779ab29b6a6c6050))
* **devcontainer:** pre-build devshell and switch to github flake inputs ([cae9e6f](https://github.com/braincraftio/konductor/commit/cae9e6f0848056704f883d6ba4e2e3c76bd7f055))
* **devshell:** add Cloudflare CLI tools and commitlint support ([571e4e3](https://github.com/braincraftio/konductor/commit/571e4e3e5031f0af3150d61d1b9197f333116ab7))
* **devshell:** add hermetic alias wrappers with bash completions ([c24c788](https://github.com/braincraftio/konductor/commit/c24c788b2637838a1b5c8733162375942ac83e05))
* **devshell:** add pulumi-language-python and native lib support ([132a754](https://github.com/braincraftio/konductor/commit/132a7546fe70b1c8217982434863e1a3a01ab616))
* **devshells:** add ci shell and forgejo tooling ([e1d1b8b](https://github.com/braincraftio/konductor/commit/e1d1b8bf85a46840bb0b9456d12e0051e5e5765b))
* **devshells:** add composable nix development shells ([e7dbf5c](https://github.com/braincraftio/konductor/commit/e7dbf5cde086eb4cbb26459b00a3de5840ff37b0))
* **devshells:** add docker tooling to full shell ([8542a89](https://github.com/braincraftio/konductor/commit/8542a89002f6b3772cc795421cbbdd985e1dd626))
* **devshells:** add konductor self-hosting shell with lean QCOW2 image ([ce3d3d1](https://github.com/braincraftio/konductor/commit/ce3d3d1a2abdc719371c4b05ead8804b2117a4d5))
* **devshells:** integrate hermetic SSH config and add VM build tools ([0273964](https://github.com/braincraftio/konductor/commit/027396429bf471861c0b86629d10dac20561ac66))
* **docker:** add dev container with IDE tools baked in ([c207a51](https://github.com/braincraftio/konductor/commit/c207a514475206133fe717a885dcdd5848331675)), closes [#dev](https://github.com/braincraftio/konductor/issues/dev)
* **docker:** add Dockerfile and bake.hcl for multi-arch builds ([61e1c10](https://github.com/braincraftio/konductor/commit/61e1c10af3efc462df2875696a4fd933a674f8d1))
* **docs-ui:** polish UI with theme toggle, copy features, and refined MDX components ([7d10864](https://github.com/braincraftio/konductor/commit/7d10864e3274f309af43c1a0033046831846bcdc))
* **domain:** add FreeIPA domain integration module ([e6ec99c](https://github.com/braincraftio/konductor/commit/e6ec99ca98577325807e46e203387b0b09abd180))
* **env:** default container registry to registry.docker.arpa ([eb8962d](https://github.com/braincraftio/konductor/commit/eb8962d733fe6b465824c5156d4c2fd5d3367f41))
* **envrc:** detect konductor environment and skip flake load ([8d9e977](https://github.com/braincraftio/konductor/commit/8d9e977efbd9e284ba8b1fe83952779a25ee8d83))
* **env:** switch Linux devshell to konductor ([96dbc99](https://github.com/braincraftio/konductor/commit/96dbc99202d778c6ce6b5280ebc819ef6855d66f)), closes [.#full](https://github.com/braincraftio/./issues/full) [.#konductor](https://github.com/braincraftio/./issues/konductor)
* **flake:** add konductor and workspace templates ([ab21b11](https://github.com/braincraftio/konductor/commit/ab21b114271174b17929809ada3bdac214644d6e)), closes [braincraftio/konductor#workspace](https://github.com/braincraftio/konductor/issues/workspace)
* **flake:** add packages.default, per-tool checks, deduplicate eval ([f662d11](https://github.com/braincraftio/konductor/commit/f662d11cb7f376c0a5471595ab471e53653392d1))
* **flake:** rebase nixpkgs onto nixos-26.05, bump dependencies ([573c3a6](https://github.com/braincraftio/konductor/commit/573c3a6bd463afb56387c5eb746b400049e34602))
* **flake:** upgrade nixpkgs 25.11 to 26.05 via gssproxy fork ([4f54d29](https://github.com/braincraftio/konductor/commit/4f54d2979a9148c8ab24066d1d9b46fb8ad72497))
* **flake:** upgrade nixpkgs 25.11 to 26.05 via gssproxy fork ([ed3dcd6](https://github.com/braincraftio/konductor/commit/ed3dcd64e48261c3354d06d7277a519bc3abdacb))
* **forgejo:** override runner with flat_workspace_mode fork ([331193f](https://github.com/braincraftio/konductor/commit/331193f345e0ae30895f00c8782f56de8a546298))
* **forgejo:** update runner fork to include_server_host and fix systemd service ([045c370](https://github.com/braincraftio/konductor/commit/045c3708b9648bde278ffafeaa986d1013716fc1))
* **frontend:** add Tauri 2.x desktop application build dependencies ([8555cf6](https://github.com/braincraftio/konductor/commit/8555cf6367f36b6bda0e674c30ce685b93246f68))
* **ghostty-web:** build-time font embedding, SSL, reverse proxy support ([3813478](https://github.com/braincraftio/konductor/commit/3813478dca08a2cdc9460fce86414c5e63de030c))
* **git:** add hermetic git credential helpers for GitHub and Forgejo ([4ba29f5](https://github.com/braincraftio/konductor/commit/4ba29f5b5966960de434958391bd9f708282711b))
* **go:** add code generation tooling ([43c59b3](https://github.com/braincraftio/konductor/commit/43c59b35ff2a1723b4a026f4e86eb65ff8e73f10))
* **go:** add Go documentation tooling and release automation ([0f60cbf](https://github.com/braincraftio/konductor/commit/0f60cbfcb6ad2d31196f2e2267499a84c5d80995))
* **harness:** tmux skill, neovim navigator fix, MCP servers, alias cleanup ([9666c77](https://github.com/braincraftio/konductor/commit/9666c77180dbca50ed2ef228da71bfa1fd7f49bf)), closes [#124](https://github.com/braincraftio/konductor/issues/124) [#132](https://github.com/braincraftio/konductor/issues/132) [#121](https://github.com/braincraftio/konductor/issues/121)
* **ide:** add neovim plugin dependencies ([c60d292](https://github.com/braincraftio/konductor/commit/c60d292aab057c139fa936ee294e9b621fef05de))
* **images:** add OCI container and QCOW2 VM builders ([33672b4](https://github.com/braincraftio/konductor/commit/33672b4297d5c44ac157b5ea9667ddf842a2327e))
* initial release ([ce1eb7f](https://github.com/braincraftio/konductor/commit/ce1eb7fea1cb2e92215b06c17ad789232e846fa6))
* **k0s:** ship k0s and k0sctl as on-demand kubernetes capability ([2319d74](https://github.com/braincraftio/konductor/commit/2319d742ea6092d3a0cc3fde8a7b03b76dac5b91))
* **k0s:** ship k0s and k0sctl as on-demand kubernetes capability ([721c4f2](https://github.com/braincraftio/konductor/commit/721c4f267786376e14340d759fefd5110a14b855))
* **k9s:** add Catppuccin Frappe theme via catppuccin/nix flake ([156eb39](https://github.com/braincraftio/konductor/commit/156eb3948566df57ef6bcbfdcdfa8ce83fa47ba0))
* **konductor:** implement multi-tier PKI and dynamic firewall management ([139ba69](https://github.com/braincraftio/konductor/commit/139ba69d5880bdd98771018e5c80851b6d66bad1))
* **kubevirt:** add EFI boot, runner user, and proxy overlay ([9a78e96](https://github.com/braincraftio/konductor/commit/9a78e960d0b7c98f1a0f7e4cc4301eb5399d4a9b))
* **kubevirt:** add serial-based virtio disk mount convention ([3c5a77a](https://github.com/braincraftio/konductor/commit/3c5a77a4e61fc8f57329f046b2cc660af2540009))
* **kubevirt:** implement golden image snapshot cloning system ([1401625](https://github.com/braincraftio/konductor/commit/1401625c0fb63bcda7cf4c52f561259bc9934188))
* **languages:** add pkgs.bun to nodejsPackages for Tauri 2.x project support ([c744a8e](https://github.com/braincraftio/konductor/commit/c744a8e06b0d1927fa6b4d8c67b55960c6ccf046))
* **lib:** add core library modules ([53edec0](https://github.com/braincraftio/konductor/commit/53edec0ddcde4c0e83053e3c5dc113b08cb1fc99))
* **linters:** add hermetic pyright wrapper with nix Python environment ([31c0105](https://github.com/braincraftio/konductor/commit/31c0105abe181a16f88528c3e28cca3fa88fb3cd))
* **mise:** add hermetic SSH config generation for nix:qcow2 task ([44b3e72](https://github.com/braincraftio/konductor/commit/44b3e726330a9a812ed6eee2f4b4bc4ea5b72d57))
* **mise:** add task runner with bash 3.2-compatible libraries ([1d1c15f](https://github.com/braincraftio/konductor/commit/1d1c15fcf7780c05075db22049a9d257f3e1f60c))
* **modules:** add JetBrains Mono Nerd Font to mkPackages ([7f6361f](https://github.com/braincraftio/konductor/commit/7f6361fa48b996859d4dceced8b174c258302db5))
* **modules:** add NixOS, nix-darwin, and Home Manager modules ([c48523c](https://github.com/braincraftio/konductor/commit/c48523cb02ac96341281f73ee2c99483e258d0b5))
* **modules:** wire mkPrograms, mkHomeFiles, mkFullEnv into home-manager module ([8771d9c](https://github.com/braincraftio/konductor/commit/8771d9c2f8713edab95628ac4a306aa9de3b63d7))
* **mount:** rewrite konductor-mount@ to TOML-based config ([df26f58](https://github.com/braincraftio/konductor/commit/df26f58195c729b6d957c9f4c587de700f069bdd))
* **neovim:** add barbar.nvim tabline plugin ([b09fda9](https://github.com/braincraftio/konductor/commit/b09fda9349f56eca0e6823e546a303192c016d5b))
* **neovim:** add github copilot integration ([0cbbd9b](https://github.com/braincraftio/konductor/commit/0cbbd9bfd2616f52d56ccc2de48088eb463c6bcb))
* **neovim:** add keymaps for AI CLIs and Neo-tree ([a481818](https://github.com/braincraftio/konductor/commit/a481818994e37722eb2895254bbcf4d0bc892354))
* **neovim:** enhance LSP and barbar integration ([ff72762](https://github.com/braincraftio/konductor/commit/ff727626647932c2faf2bfa129c4961f8e2e8fef))
* **neovim:** enhance nvim-cmp with icons, sorting, and cmdline completion ([56eb981](https://github.com/braincraftio/konductor/commit/56eb98103f26ba5851a255dab4f98f6207119b8b))
* **neovim:** enhance telescope, treesitter, conform, and which-key ([8932c9d](https://github.com/braincraftio/konductor/commit/8932c9dfd3064de4d5d9e97b4cafa170763d063b))
* **nix:** nftables DNAT, PKI module, devshell refactor ([ff5c22d](https://github.com/braincraftio/konductor/commit/ff5c22d19bae6e8a2bb08e291be516d57f7b8211))
* **oci:** replace 117GB build closure with runtime-only transfer ([d1b982f](https://github.com/braincraftio/konductor/commit/d1b982f6d319b0069303fe7e9b5f9a3c6698607c))
* **opencode:** add commit command and improve skill documentation ([fdc23e6](https://github.com/braincraftio/konductor/commit/fdc23e6a746a2c546626724f3fb51bf049668093))
* **opencode:** add git-commit skill for conventional commits ([c6d644b](https://github.com/braincraftio/konductor/commit/c6d644b91887e71b35c5824e23d1105adb50be51))
* **opencode:** add mcp servers and fix title generation ([267b3eb](https://github.com/braincraftio/konductor/commit/267b3ebc56f5af4b4edde4f6f383b9e8ee0311b1))
* **overlays:** add nixpkgs-unstable and version-pinned overlays ([97e86b4](https://github.com/braincraftio/konductor/commit/97e86b4744af891d11c8bb8a4c9b99299ca4569e))
* **overlays:** pin atuin 18.17.0 via self-contained overlay ([4a70653](https://github.com/braincraftio/konductor/commit/4a706532ffe19ecd278737b2762e40d928633b68))
* **packages:** add ansible engine package category ([f72881b](https://github.com/braincraftio/konductor/commit/f72881b533462f2d19148b9c4f9ad16a04f8015c))
* **packages:** add package composition modules ([2c943e3](https://github.com/braincraftio/konductor/commit/2c943e3db2ef65ee4d404e870459ff7e9df16a90))
* **pki:** add Python PKI certificate generation package ([449b2a5](https://github.com/braincraftio/konductor/commit/449b2a5288ee800b0f552306918d5a21e3b316ff))
* **pki:** add source tree self-discovery and cross-validation ([d0695d4](https://github.com/braincraftio/konductor/commit/d0695d41470573a2d8f68d1b5083be85f657b574))
* **pki:** add system trust installation for Docker and TLS clients ([8c1834a](https://github.com/braincraftio/konductor/commit/8c1834a8b1106671cc2968683abfc4426a5f91a9))
* **pki:** auto-detect hypervisor CA for cross-signing with graceful fallback ([d4b07d3](https://github.com/braincraftio/konductor/commit/d4b07d368a508cdbd04c9dd8d61c106d1dfd1293))
* **pki:** cross-sign VM CA with platform CA via python PKI utility ([8649cc4](https://github.com/braincraftio/konductor/commit/8649cc43b2f407b2b418619f0f54458312f79383))
* **pki:** replace OpenSSL CLI with python3 -m pki in NixOS services ([7f9553b](https://github.com/braincraftio/konductor/commit/7f9553b6c7768e832ed64ce1a15bedb3c6a9f462))
* **policy:** add repo-level .forgejo/envrc enforcement ([8dbdfc6](https://github.com/braincraftio/konductor/commit/8dbdfc631f546d833a5c625992c3e98d825512f8))
* **preflight:** show image pipeline targets before build ([abb4ed3](https://github.com/braincraftio/konductor/commit/abb4ed3481c659d77ca122555a973df8e48c2404))
* **programs:** add neovim and tmux configurations ([89017e6](https://github.com/braincraftio/konductor/commit/89017e629e96666b9f1dba56fd8197d7b389a54c))
* **pulumi:** add pyright to pythonDeps for Pulumi typechecker ([6f7dbd8](https://github.com/braincraftio/konductor/commit/6f7dbd8683e0c2df9eb8e03f3fd764e20b93c32c))
* **pulumi:** provide all provider SDKs and runtime deps via nix withPackages ([aacc973](https://github.com/braincraftio/konductor/commit/aacc97391a7b9be53dfe781c73e57f143f42e523))
* **pulumi:** wheel-pin Pulumi SDK 3.244.0 with matching CLI and providers ([d10b205](https://github.com/braincraftio/konductor/commit/d10b205dcee734f9025a325ee638cdfea5c659dc))
* **qcow2,pki:** add services.toml to build userdata, fix wildcard key perms ([8394c2a](https://github.com/braincraftio/konductor/commit/8394c2a3c35e886c5d278c855041c523a06a3f75))
* **qcow2:** add 27 pre-installed vscode extensions and default settings ([63434eb](https://github.com/braincraftio/konductor/commit/63434eb4988a46b30945fc78a3551a8f60892491))
* **qcow2:** add cloud-init proxy configuration support ([59c2a06](https://github.com/braincraftio/konductor/commit/59c2a06906e655eea4e9e473d613236e63ec1077))
* **qcow2:** add cluster, registry, and all-in-one pipeline tasks ([be0b5e6](https://github.com/braincraftio/konductor/commit/be0b5e660a0d480a36fa58318844cbfefe0429dc))
* **qcow2:** add containerDisk image and size optimizations ([02d50da](https://github.com/braincraftio/konductor/commit/02d50da8c5ca7342039c7d505e188d97fcb55546))
* **qcow2:** add docker-dev DNS, runner proxy, ttyd sudo, PKI trust store, CI workflow split ([709cfd1](https://github.com/braincraftio/konductor/commit/709cfd1815f80fcbb71ed070f50178b0f7decfb5))
* **qcow2:** add dynamic host user and nix:qcow2:run task ([601ce1a](https://github.com/braincraftio/konductor/commit/601ce1abe80f51c3e2c8fc6f1e116b3113193d48))
* **qcow2:** add dynamic hypervisor CA trust and global git configuration ([5c035b1](https://github.com/braincraftio/konductor/commit/5c035b1145de61ca6ac6aa6e5c49aefbfef0f069))
* **qcow2:** add home-manager for built-in user home directories ([2282ca4](https://github.com/braincraftio/konductor/commit/2282ca41fe7b9a9adaff69de5154e5ba37a125c5))
* **qcow2:** add mise task with cloud-init user provisioning ([ab522df](https://github.com/braincraftio/konductor/commit/ab522df92bec29d7899a72f2abbd191411f70e3d))
* **qcow2:** add multi-user service orchestration with systemd templates ([8282a9b](https://github.com/braincraftio/konductor/commit/8282a9bc055a3645cb1d065f7866b79ff579104c))
* **qcow2:** add preflight check and fix rsync excludes ([5787aa6](https://github.com/braincraftio/konductor/commit/5787aa63e988bdd8ca7e335dd93ad667e4688f04))
* **qcow2:** add runme build automation and direnv integration ([64d5d33](https://github.com/braincraftio/konductor/commit/64d5d33245a8abe7aecfd81c181b2def780b2fce))
* **qcow2:** add runner-test task and OVMF session variables ([488046e](https://github.com/braincraftio/konductor/commit/488046ed3103bc0456984dfc75fdbaab646864e0))
* **qcow2:** add self-hosting capabilities and virtio performance ([f2b3b11](https://github.com/braincraftio/konductor/commit/f2b3b11694f4667e012ba6dc6979d45ab6b7b5c7))
* **qcow2:** add SSH client config for localhost:2222 in /etc/ssh/ssh_config ([f17465d](https://github.com/braincraftio/konductor/commit/f17465d107da64518cbff97ede2a2eebe2a9530b))
* **qcow2:** add system-wide FHS compatibility for VS Code Remote SSH ([e349bc2](https://github.com/braincraftio/konductor/commit/e349bc27a7c011dc07e69c7e7813c0862eb714b0))
* **qcow2:** add VM lifecycle tasks and auto-enter devshell ([48a66c2](https://github.com/braincraftio/konductor/commit/48a66c2e3fb8de9723875868bc806a363690de53))
* **qcow2:** add VS Code Remote SSH support via buildFHSEnv ([d5f7d5c](https://github.com/braincraftio/konductor/commit/d5f7d5c5535e4e4745205f2cacfcfc484e94c3b6))
* **qcow2:** add VS Code Remote SSH support via nixos-vscode-server ([a1251be](https://github.com/braincraftio/konductor/commit/a1251be86d215445c7971ed60533beb2dcebbda8))
* **qcow2:** bake CI devshell closure into image, fix runner deadlock ([70c1ec1](https://github.com/braincraftio/konductor/commit/70c1ec15934bae6e8d1a1e45007c70eadddcd8ad))
* **qcow2:** bake flake inputs into image, read-only host store substituter ([d0ef72f](https://github.com/braincraftio/konductor/commit/d0ef72f12e44d6f3c9b3542ea4eebd875ad147bf))
* **qcow2:** enable /etc overlay with systemd initrd for runtime config ([15688ca](https://github.com/braincraftio/konductor/commit/15688ca145531406abb04dd755661d9d069d152c))
* **qcow2:** enable web terminal services with wantedBy=[] ([a8308bd](https://github.com/braincraftio/konductor/commit/a8308bd6eeba52e9344adc46aa6d99fe82d70743))
* **qcow2:** enterprise terminal access control, fix circular dependency ([d208084](https://github.com/braincraftio/konductor/commit/d208084abbb0fd6d3035ee05055e84bde47ab016))
* **qcow2:** host nix store overlay for build acceleration ([1f76813](https://github.com/braincraftio/konductor/commit/1f7681365442d878739d10603767edddd6de077d))
* **qcow2:** implement multi-user vscode service orchestration ([31b8320](https://github.com/braincraftio/konductor/commit/31b83200c5d98b4baebd1dd906bfb80b003d2f90))
* **qcow2:** integrate open-sesame headless daemons into konductor VM ([a6f6831](https://github.com/braincraftio/konductor/commit/a6f683197f8b692b8a1f8fa11fbdcbea78797f8a))
* **qcow2:** pre-install full konductor toolchain and EFI boot ([990d5c9](https://github.com/braincraftio/konductor/commit/990d5c9d2b64e58fabe43941ac5ccdc5ee59ea8b))
* **qcow2:** provenance verification service and MOTD ([961cb36](https://github.com/braincraftio/konductor/commit/961cb3624a050bfc39d982bcda0dd7df6c9dd0ed))
* **qcow2:** registry.docker.arpa workflow with cluster CA TLS ([13b1acb](https://github.com/braincraftio/konductor/commit/13b1acb31a5b97e226392edf104c69f87e2a01f4))
* **qcow2:** runner user CI environment integration ([b3b8d00](https://github.com/braincraftio/konductor/commit/b3b8d00e43590ec2a4c35a3b13ec92a4d6673a10))
* **qcow2:** ship open-sesame headless secret vaults in konductor image ([891f043](https://github.com/braincraftio/konductor/commit/891f043f9c0429c75fbeb28fadbb6e3041baa79f))
* **qcow2:** SSH agent forwarding propagation for Open Sesame vaults ([5c9dd68](https://github.com/braincraftio/konductor/commit/5c9dd689fdbf5c1698a1782df7c618e00d340d86))
* **qcow2:** SSH key-only auth, validate-services cleanup ([2a3b8a8](https://github.com/braincraftio/konductor/commit/2a3b8a82a975816893e03c7794a66b0e4c692000))
* **qcow2:** supply chain provenance and multi-tag OCI workflow ([5ea324d](https://github.com/braincraftio/konductor/commit/5ea324d7fe5e63e407be49d8ea6fa8986e031fc5))
* **qcow2:** system-wide open-sesame headless for all users including cloud-init ([834bfee](https://github.com/braincraftio/konductor/commit/834bfeebd07100a00e2d8b41435d28a2e225aa01))
* **restty-web:** add restty WebGPU/WebGL2 terminal as third web TTY option ([2c98b8b](https://github.com/braincraftio/konductor/commit/2c98b8ba81cc1bcbcab74c7df254f43c8ca38f4c))
* **runme:** add progressive disclosure task naming convention ([bea9ee1](https://github.com/braincraftio/konductor/commit/bea9ee14ef47b1729d6a0c3a646065351f9cb059))
* **runner:** point forgejo-runner-src at central01 Forgejo ([908864c](https://github.com/braincraftio/konductor/commit/908864c367dafb70e29cc0b6668a03bffa0751ea))
* **shell:** add atuin shell history with workspace-aware fuzzy search ([4a268eb](https://github.com/braincraftio/konductor/commit/4a268eb51a8196f26b022c3e01fb8ac1734dc705))
* **shell:** add grep wrapper using ripgrep with GNU flag compatibility ([90fc163](https://github.com/braincraftio/konductor/commit/90fc163d60a9ed0e8ace3c72b660f82b45e9ba0d))
* **shell:** native bashrc with hermetic aliases and kubectl completion ([0d4d6d4](https://github.com/braincraftio/konductor/commit/0d4d6d4758d6b771b33fe7bd9759504c65d5ba26))
* **shell:** optimize prompt for actionable info, move ambient context to tmux ([5020526](https://github.com/braincraftio/konductor/commit/5020526927399b055fe447cab49ea7a37d6452a1))
* **tmux:** add which-key keybinding discovery and smart session management ([46371be](https://github.com/braincraftio/konductor/commit/46371be5a4c732ad3564a5df8fb06c55154606fd))
* **tmux:** complete configuration rewrite with catppuccin rounded style ([b6a45ce](https://github.com/braincraftio/konductor/commit/b6a45cee7e4e25f0cda4f70c38c50ceaf9c0ca54))
* **tmux:** SSOT bashrc integration with direct direnv environment loading ([62eb744](https://github.com/braincraftio/konductor/commit/62eb744de8fa29c8803a49a3d90c606f23c2ec60))
* **tree:** switch wrapper from tree to eza with pattern-based filtering ([6fc9ddf](https://github.com/braincraftio/konductor/commit/6fc9ddf4e43087d440b6e3b7dbdb75440b1b316c))
* **ttyd:** add web terminal with embedded fonts and systemd module ([d7a5fe7](https://github.com/braincraftio/konductor/commit/d7a5fe72f1a669400680c3aaf0a3e40d06d898c3))
* **ttyd:** durable sessions, theme SSOT, clipboard fix, auth pre-wiring ([7be290e](https://github.com/braincraftio/konductor/commit/7be290eb4b590dd14381e7bfe86e4777df806ba7)), closes [101010/#f0f0f0](https://github.com/101010/konductor/issues/f0f0f0)
* **ttyd:** durable sessions, theme SSOT, clipboard fix, auth pre-wiring ([ce86817](https://github.com/braincraftio/konductor/commit/ce868179fa832fe13f1ab24910b20484cd6c1271)), closes [101010/#f0f0f0](https://github.com/101010/konductor/issues/f0f0f0)
* **ttyd:** rebuild frontend with yarn Berry for font and clipboard injection ([1fff347](https://github.com/braincraftio/konductor/commit/1fff34793dc7605e5a077d008d43767dcfd3fea6))
* **ui:** implement persistent sidebar and enhance theme system ([36fc844](https://github.com/braincraftio/konductor/commit/36fc844b81d39047dbc419a497ae797285a3a187))
* **ui:** overhaul home and docs with premium design ([fd71836](https://github.com/braincraftio/konductor/commit/fd7183619f8dc1d7bbbfa02a15ca0357a0aec638))
* **ui:** refine documentation visuals ([42f81bd](https://github.com/braincraftio/konductor/commit/42f81bd3908eab1508703f5c232b14dec7e07193))
* **versions:** bump Go from 1.24 to 1.25 ([6c358af](https://github.com/braincraftio/konductor/commit/6c358af75a9c3b615d425fcaf97ef3e037619f73))
* **workflow:** add konductor provenance to validation summary ([0e74e46](https://github.com/braincraftio/konductor/commit/0e74e46d8a75d5a0cc18e261d5cbf8c683c6aa6d))
* **www:** add collapsible sidebar toggle for manual pages ([dafed07](https://github.com/braincraftio/konductor/commit/dafed070d20113d24e69d0948e66a75889da62a1))
* **www:** add konductor.sh Astro site with Aurora design system ([b489ab5](https://github.com/braincraftio/konductor/commit/b489ab569f8920e3756573863055e2019ffabd5b))

### Bug Fixes

* **ai:** remove anthropic.claude-code vscode extension ([aa6f608](https://github.com/braincraftio/konductor/commit/aa6f6081a4c08c9fa78d504d919626cc6d7ec54e))
* **ai:** use claude-code-bin for bundled native binary ([1115c71](https://github.com/braincraftio/konductor/commit/1115c71b71e37564d6b9e46b511d43161bf21d5f))
* **ansible-lint:** floor-not-ceiling config resolution, deduplicate .gitignore ([c37358a](https://github.com/braincraftio/konductor/commit/c37358af7b3d8cb5b978abc726aa7121a18e74d1))
* **ansible-lint:** pin to python313Packages to match ansible toolchain ([e52e7e4](https://github.com/braincraftio/konductor/commit/e52e7e4dd8f81a60528b88d157ae9755257560e7))
* **atuin:** pin 18.16.1, remove rust-overlay dependency ([e8a029e](https://github.com/braincraftio/konductor/commit/e8a029e78a3da1be0ab6fc4db8d95eba634e0b22))
* **atuin:** use rust-overlay toolchain for rustc >= 1.96.1 ([d80b974](https://github.com/braincraftio/konductor/commit/d80b974fdf535430a06405c1c5b7c78b2c94ac99))
* **build:** align BUILD.md CONTAINER_IMAGE default to braincraft/konductor ([e2a345f](https://github.com/braincraftio/konductor/commit/e2a345f6f0d187fc33a2a0a8f3b3cf66862e1944))
* **build:** define QCOW2_BUILD_FILE in BUILD.md runme tasks ([a4f6dc7](https://github.com/braincraftio/konductor/commit/a4f6dc74e6895fb38e15fde86d078ed8cc1c9c28))
* **build:** disable slidev plugin, complete home-manager devshell parity ([cf8b2f0](https://github.com/braincraftio/konductor/commit/cf8b2f04f9780ef8b57b3d0ffac58fa8c9cddbb3))
* **build:** redirect pytest cache to /tmp to avoid permission denied warning ([5c39425](https://github.com/braincraftio/konductor/commit/5c3942580af0f3565d91931f69aecc5b610f9ba1))
* **build:** remove build host user from cloud-init user-data ([c67ae6a](https://github.com/braincraftio/konductor/commit/c67ae6adc20939d5ff04d7b13a741d2e255c6ea2))
* **build:** remove build host user from cloud-init user-data ([13fa976](https://github.com/braincraftio/konductor/commit/13fa97602a5d3318f7c9fd7417da1d5381f2cce5))
* **build:** remove build-time proxy config from sealed QCOW2 image ([4aa1618](https://github.com/braincraftio/konductor/commit/4aa161870148cf6b59c709090b1c92b86f1f980d))
* **build:** resolve nix PATH for sudo guestfs commands ([f57b0bd](https://github.com/braincraftio/konductor/commit/f57b0bd2bfc480c7366c97c1bc26573a16f9f4e9))
* **build:** restore containercraft/konductor for PROMOTE_IMAGE defaults ([f7c2d97](https://github.com/braincraftio/konductor/commit/f7c2d97e12d15e1ef4c88eaa9b4984bf409668ff))
* **build:** separate build and push phases between OCI.md and BUILD.md ([44f4c2d](https://github.com/braincraftio/konductor/commit/44f4c2dca5fd3328fb75224a7f3ac8b28b36e16e))
* **build:** use absolute path for date command in qcow2 tasks ([be29230](https://github.com/braincraftio/konductor/commit/be29230ec6d04cf750d105957068f60088afb113))
* **build:** use containercraft/konductor for all CONTAINER_IMAGE defaults ([aa77ffc](https://github.com/braincraftio/konductor/commit/aa77ffc6de2e0d9f3361eb9338dca5c9d850bf9f))
* **build:** use current user for result/ dir (QEMU needs write access) ([c1aa8bd](https://github.com/braincraftio/konductor/commit/c1aa8bd9c6fa14baf41009dda274014760b7947d))
* **build:** use kc2 group for shared access and fix OCI push ([cbf9f73](https://github.com/braincraftio/konductor/commit/cbf9f731b2bf1dc8a002c45e693a4261ebf08dad))
* **ci,qcow2:** fix ttyd service ordering race and tolerate exit code 4 ([e4b4ac7](https://github.com/braincraftio/konductor/commit/e4b4ac70229387c3503a02f97d06e0b55bb5fe89))
* **ci:** add --check-tmpdir=ignore to virt-sparsify ([cd353f0](https://github.com/braincraftio/konductor/commit/cd353f0d9d8c509b33d9a1ede4b00eb66578e0c1))
* **ci:** add CWD write check to preflight, fix /opt/konductor dir perms ([b0fbebc](https://github.com/braincraftio/konductor/commit/b0fbebcf38a0c7f0c7065bce1b95821b1f9f2383))
* **ci:** add debug tracing to vendor and build steps ([3041648](https://github.com/braincraftio/konductor/commit/3041648b54df7b8b271e87ebb65a6fc3c1bb8f19))
* **ci:** add forked runner validation and use ripgrep consistently ([04345c0](https://github.com/braincraftio/konductor/commit/04345c0fcd068b2d8bec9f0b97246c899d3208cb))
* **ci:** add GIT_PAGER=cat to suppress terminal warning ([c35dc4d](https://github.com/braincraftio/konductor/commit/c35dc4d41e4c45e8cf1e77ec5e504326b04d05c9))
* **ci:** add GitHub Actions nix store cache, disable FlakeHub telemetry ([41a7ba6](https://github.com/braincraftio/konductor/commit/41a7ba699a6073127503a8fc03762c34fd0f4add))
* **ci:** add infrastructure repo clone, quiet CI output ([83c204a](https://github.com/braincraftio/konductor/commit/83c204ade0d02aa79efeb5d9ce2f8603ba585b86))
* **ci:** add OVMF to forgejo-runner service and nixos-rebuild preflight ([875d6f4](https://github.com/braincraftio/konductor/commit/875d6f4d56f8268ae3e63eceb190de2069834be6)), closes [.#konductor](https://github.com/braincraftio/./issues/konductor)
* **ci:** add shared repo config, permission restore, and shallow fix ([0d89f9f](https://github.com/braincraftio/konductor/commit/0d89f9fcdf41495f5fd6248efd23aabca7cb15a6))
* **ci:** add vendor flake inputs step to ci-pipeline ([82119cb](https://github.com/braincraftio/konductor/commit/82119cb38a15d9a71d3ad19f3fbd812e69c5cbe3))
* **ci:** align runme pipeline with proven build.md patterns ([04881c4](https://github.com/braincraftio/konductor/commit/04881c44e25d3d63ad6d7fea288015e946148291))
* **ci:** align workflow paths and image defaults with current repo layout ([c29af5f](https://github.com/braincraftio/konductor/commit/c29af5f7f8646a63d36c43315ca72752c1f86b71))
* **ci:** checkout infrastructure repo for pulumi platform deployment ([9860427](https://github.com/braincraftio/konductor/commit/98604270aea3f96963fc491ad6cb7c0b18ee2651))
* **ci:** complete pipeline with validation and promotion steps ([87a52cf](https://github.com/braincraftio/konductor/commit/87a52cf009df952782829d60b0e63b19d90ad871))
* **ci:** correct repo name in runner validation, quiet git push ([f3f29b7](https://github.com/braincraftio/konductor/commit/f3f29b7928296742f33ed3c5c1ef962894923afa))
* **ci:** correct repo name in runner validation, quiet git push ([7c829af](https://github.com/braincraftio/konductor/commit/7c829af290549ac3f263684ee203984af91e0742))
* **ci:** GITHUB_ENV heredoc syntax and remove grep alias ([753522f](https://github.com/braincraftio/konductor/commit/753522fa5227bed85849accb165ace051baa0279))
* **ci:** hardcode registry.docker.arpa in build, rename to projv-engprod ([ab78f93](https://github.com/braincraftio/konductor/commit/ab78f937f83e02fd8635bc4abd8c2ed93a7729da))
* **ci:** increase flake-check timeout and add libstdc++ to LD_LIBRARY_PATH ([9cee30e](https://github.com/braincraftio/konductor/commit/9cee30e4ee82d0cec78ced391357ad42abc22312))
* **ci:** increase validate:runner workflow poll timeout to 90 minutes ([c0eb677](https://github.com/braincraftio/konductor/commit/c0eb6779c14da362f56fe7b6021b691983d2dcfb))
* **ci:** move promote registry auth early for fast-fail, fix skopeo authfile ([4ef190d](https://github.com/braincraftio/konductor/commit/4ef190d442d2ec792a35f457fcbdf47a996858ac))
* **ci:** pin semantic-release plugin versions, update GitHub Actions ([9e26626](https://github.com/braincraftio/konductor/commit/9e26626fd3d8e144837c90d032a6d1ec7223b7a5))
* **ci:** pre-build with same --override-input flags VM uses ([a120e26](https://github.com/braincraftio/konductor/commit/a120e26490971c4ec99cf0f6c771d781d7ab9921))
* **ci:** quiet noisy output, fix VM repo setup for cache hits ([57bbffe](https://github.com/braincraftio/konductor/commit/57bbffe51a68f80daba8f268ba5e853bb2eb2085))
* **ci:** redirect virtiofsd output to log and disown ([34a5039](https://github.com/braincraftio/konductor/commit/34a5039d193dea4060edc5bf6d377cb93867074a))
* **ci:** reduce virtiofs request queues to 2 with queue-size 256 ([0da00fc](https://github.com/braincraftio/konductor/commit/0da00fcd6397fe040e1134cf834f2d8f5129ef35))
* **ci:** remove hanging unshallow, add set -x for runner validation debug ([1f935ab](https://github.com/braincraftio/konductor/commit/1f935ab5e0313f8d354048432123efea06f56b18))
* **ci:** remove nixos-rebuild switch from validation workflow ([4655db8](https://github.com/braincraftio/konductor/commit/4655db8d9d11dd2e2532c5882ed4937fef1213ea))
* **ci:** remove set -u from provenance to fix runme env corruption ([8049e49](https://github.com/braincraftio/konductor/commit/8049e494a25f159925e9c57e6163ad8010db30bd))
* **ci:** remove set -x debug trace from dev:vendor task ([d0360e2](https://github.com/braincraftio/konductor/commit/d0360e2f8a9defe263f6cfbedadea2eec7182640))
* **ci:** remove set -x from vendor task ([66d4c3b](https://github.com/braincraftio/konductor/commit/66d4c3b4cabda24616fc312a35bf153baff4876f))
* **ci:** replace cycjimmy action with direct npx semantic-release ([9462a50](https://github.com/braincraftio/konductor/commit/9462a50e90525c4822d67074e3b33b195ec200cb))
* **ci:** replace inline shell with runme tasks ([6bda065](https://github.com/braincraftio/konductor/commit/6bda065ba1289dab78477c820a49108df98e5c09))
* **ci:** reset-failed virtiofsd-nixstore after stop to allow re-creation ([a72bd1b](https://github.com/braincraftio/konductor/commit/a72bd1b3231220a5b4abdda843a1dcf81e5e1fa0))
* **ci:** resolve gc failure from virtiofsd fd exhaustion on overlayfs ([55de1ca](https://github.com/braincraftio/konductor/commit/55de1cac84cd26759a10319463a698bbb5bbf55d))
* **ci:** restart host-store automount after nixos-rebuild switch ([76f655a](https://github.com/braincraftio/konductor/commit/76f655a8f1d59e92cdaeaa8aa91734496e260948))
* **ci:** restore absolute shell path in cloud-init user-data ([e1d6c9c](https://github.com/braincraftio/konductor/commit/e1d6c9ca0aa2ce73251ee0e6791fb654253a8438))
* **ci:** restore group permissions after nixos-rebuild in dev:rebase ([f894aae](https://github.com/braincraftio/konductor/commit/f894aae3e5605b4e6778913db44b606c6da9db27))
* **ci:** retry gc up to 3 times to handle overlayfs fd exhaustion ([eedc58e](https://github.com/braincraftio/konductor/commit/eedc58ea836a0954ad16b49f37b00e5af99fd6ee))
* **ci:** rewrite provenance to write file directly, no multi-line bash vars ([3fccdf2](https://github.com/braincraftio/konductor/commit/3fccdf242f9440fc25cb8ced11a93882627ca4d4))
* **ci:** separate push and promote registry targets ([c67916d](https://github.com/braincraftio/konductor/commit/c67916d6373c1c5854b4b9925645ea70ec62ddbc))
* **ci:** split virtiofsd into background runme block to prevent hang ([8b3dcda](https://github.com/braincraftio/konductor/commit/8b3dcda24630830f809c6e36203855bf4f4f0106))
* **ci:** strip NIX_CONFIG access-tokens in vendor task as defense-in-depth ([be966a3](https://github.com/braincraftio/konductor/commit/be966a39702be45d12164e733115799885f22572))
* **ci:** switch to cachix nix installer, drop pnpm cache ([735015b](https://github.com/braincraftio/konductor/commit/735015b909095fb637206768688ee39b5f9036ab))
* **ci:** unpin semantic-release versions, let npm resolve compatibility ([2cdedfa](https://github.com/braincraftio/konductor/commit/2cdedfaf36bef2d31742244dc0f95c7406aed9d4))
* **ci:** unset GITHUB_TOKEN before nix operations, fix statix lint warnings ([4e78b6e](https://github.com/braincraftio/konductor/commit/4e78b6e5219d35708e10fbb9346080f90aec1ceb))
* **ci:** unset GITHUB_TOKEN before nix vendor to prevent Forgejo token leaking to GitHub API ([69c17f9](https://github.com/braincraftio/konductor/commit/69c17f9e4c7883f9a09be1b6746f458fc91190c0))
* **ci:** unshallow workspace before validate:runner push ([a833533](https://github.com/braincraftio/konductor/commit/a833533e58d06d8d0aa4dbe0be675aee8e0e9150))
* **ci:** use --inode-file-handles=prefer for unprivileged virtiofsd ([a38ca16](https://github.com/braincraftio/konductor/commit/a38ca164a3ecb270e7af424bc796b2ababc9b503))
* **ci:** use default virtiofs queue config (single request queue) ([e44cdc0](https://github.com/braincraftio/konductor/commit/e44cdc02eb363e7bd2deda0b331f9fc2f4ca4d82))
* **ci:** use explicit path iteration for libstdc++ detection in preflight ([8f3c748](https://github.com/braincraftio/konductor/commit/8f3c748dba8be94b70d80b18c9c9772e3c75832f))
* **ci:** use fd instead of find for directory permission fix ([1434dbe](https://github.com/braincraftio/konductor/commit/1434dbea28bc91a5cf04dffa21372a162eb256b1))
* **ci:** use git clone for infrastructure repo (actions/checkout path sandboxed) ([266c432](https://github.com/braincraftio/konductor/commit/266c432f79d538598d24511f10bfe80a460ec168))
* **ci:** use git-clean flake ref in VM rebuild for host-store cache hits ([46513d5](https://github.com/braincraftio/konductor/commit/46513d565b73622f76b8534a9a575115db3d223f))
* **ci:** use native EnvironmentFile for runner proxy, remove curl health check, fix k9→flake paths ([4a1d317](https://github.com/braincraftio/konductor/commit/4a1d317d62c9b19274c92488988d97c0e31510cb))
* **ci:** use nix store paths for vendored inputs instead of rsync copies ([f79bd65](https://github.com/braincraftio/konductor/commit/f79bd6537b9145690bfaf438e553571a7134d641))
* **ci:** use PATH-resolved bash, pre-build toplevel for VM cache ([348a262](https://github.com/braincraftio/konductor/commit/348a262455c47fe5667a3e7768ddf24704a3b34c))
* **ci:** use projv-engprod/konductor as default image in ci-build workflow ([16840a2](https://github.com/braincraftio/konductor/commit/16840a2d817be851a4c931853e1341b0f09c5cb9))
* **ci:** use ripgrep syntax in docker validation ([956662e](https://github.com/braincraftio/konductor/commit/956662e02f6c256c92b1e55d5b64478f380487b0))
* **ci:** use setsid to fully detach virtiofsd from runme process tree ([733b838](https://github.com/braincraftio/konductor/commit/733b83832b645439294fea9500e5214e9f93d154))
* **ci:** use system-scope systemd units for virtiofsd in headless CI ([27c19f1](https://github.com/braincraftio/konductor/commit/27c19f135076815225d5b98056f8e89cfc8f069e))
* **ci:** use systemd-run for virtiofsd instead of runme background ([90c08d1](https://github.com/braincraftio/konductor/commit/90c08d1fe431256cd2298f0b3b4cc5913bc2a9f3))
* **ci:** use vendored inputs for dev:rebase to avoid network fetches ([57e4954](https://github.com/braincraftio/konductor/commit/57e49546a6ee2ec1b89076c94202dae19c188e6f))
* **claude-code:** render context bar with UTF-8-safe glyph repeat ([a3579ce](https://github.com/braincraftio/konductor/commit/a3579ced45897c9dd57727e2ee33d6ebeb816918))
* **cloud-init:** add --refresh flag for FlakeHub URL mismatches ([506b302](https://github.com/braincraftio/konductor/commit/506b302d756497b6c2b78ba06d975a37dbe6b432))
* **cloud-init:** move 9p mount to runcmd for late execution ([a3d28d0](https://github.com/braincraftio/konductor/commit/a3d28d0fe7e64f75d78818cd193ab9bfa63294c9))
* **cloud-init:** populate home dirs from skel at boot, not login ([c42e77f](https://github.com/braincraftio/konductor/commit/c42e77f2bd6680ab35a34a27720da774fce91f68))
* **cloud-init:** quote runcmd shell commands with colons for YAML parsing ([280e69a](https://github.com/braincraftio/konductor/commit/280e69a51fb7f964f1154fcddb0924094d3f3d9b))
* **cloud-init:** reserve uid 1000 for dynamic host user ([3a10985](https://github.com/braincraftio/konductor/commit/3a109858a85f59e4c8664703d589d1e1707c9ea9))
* **cloud-init:** use full nix path and clean stale builds ([b34de88](https://github.com/braincraftio/konductor/commit/b34de88612f700677c59f87260f19c2f167d57a3))
* **cloud-init:** use full path for nix in runcmd ([2c497ba](https://github.com/braincraftio/konductor/commit/2c497ba850e10ac584fed7e86c8ce93cc591ab5c))
* **config:** use transparent Catppuccin Frappé skin for k9s ([9ddd959](https://github.com/braincraftio/konductor/commit/9ddd959aef42c93a34afe7c808bc3177565b34c0)), closes [#303446](https://github.com/braincraftio/konductor/issues/303446)
* **darwin:** enable CGO for direnv build on aarch64-darwin ([1b1ea09](https://github.com/braincraftio/konductor/commit/1b1ea09e307a77442d768576686371f32e7591ca)), closes [direnv#194](https://github.com/braincraftio/direnv/issues/194)
* **darwin:** exclude setproctitle/LLVM deps on macOS Tahoe ([ac41f10](https://github.com/braincraftio/konductor/commit/ac41f104ef6ff54480642b23bc378b1b0449cc12))
* **darwin:** force lld for packages hitting ld64 SIGTRAP on macOS 26 ([210ca58](https://github.com/braincraftio/konductor/commit/210ca58d62acb2c06970481b9b59b4af004f46f5)), closes [NixOS/nixpkgs#116700](https://github.com/NixOS/nixpkgs/issues/116700)
* **deploy:** add containers policy.json and sudo -E for env preservation ([5ddd14c](https://github.com/braincraftio/konductor/commit/5ddd14ce8b6b4c619501a3412059cd0db1c50a7b))
* **deploy:** correct interface mapping and devshell loading ([06f541f](https://github.com/braincraftio/konductor/commit/06f541fefd92f36edc37d7cea55b3e46423ac83f))
* **devcontainer:** workspace path and git config defaults ([e7eaeb2](https://github.com/braincraftio/konductor/commit/e7eaeb2d702f5eaeb40e924103969c063dbe2a46))
* **devshell:** ensure withPackages python3 wins PATH over bare interpreter ([1d11aa3](https://github.com/braincraftio/konductor/commit/1d11aa3b7c804b13ce62672570b2662726fc4882))
* **devshell:** remove XDG exports that caused literal $HOME directory ([eb9131b](https://github.com/braincraftio/konductor/commit/eb9131b2813a1e24d487c670b331f1db098d694e))
* **devshells:** make frontend extend konductor for QCOW2 builds ([6d4f054](https://github.com/braincraftio/konductor/commit/6d4f0548841b2762c478251d1f83af51dcbbcc6c))
* **devshells:** move forge CLIs to cli.nix, remove runner from konductor ([8d7b1ca](https://github.com/braincraftio/konductor/commit/8d7b1caaec262f7d35628a707a0d259571f2da8e))
* **devshells:** restrict konductor and ci shells to Linux ([9c0b8e0](https://github.com/braincraftio/konductor/commit/9c0b8e06e0ba671357d3e24c092b25f7b6731988)), closes [.#konductor](https://github.com/braincraftio/./issues/konductor) [.#full](https://github.com/braincraftio/./issues/full)
* **devshells:** show only konductor banner in konductor shell ([f17e886](https://github.com/braincraftio/konductor/commit/f17e8867286a6dbc9f958f7b862a40e72887ed80))
* **direnv:** guard use flake for child source_up inheritance ([3f3acec](https://github.com/braincraftio/konductor/commit/3f3acec1596301292beb84d0d00ee8acf3cb698e))
* **docker:** create writable /tmp directory in Dockerfile ([5924863](https://github.com/braincraftio/konductor/commit/59248633da211121ad296302e6eb50155e122c59))
* **docs:** fix double headers and enhance typography ([a5c5d56](https://github.com/braincraftio/konductor/commit/a5c5d5626c5c23a586f8ee8d8de12ff28533977f))
* **domain:** create /bin/bash symlink for IPA users, remove config_file_version ([2e7e97d](https://github.com/braincraftio/konductor/commit/2e7e97d542365b6c654b157268e90c0459d73edc))
* **domain:** rewrite sssd preStart to prevent config clobber and crash ([e2fdb1d](https://github.com/braincraftio/konductor/commit/e2fdb1de51895cf0e63ebff06eb76e7f1c8fce42))
* **domain:** start rpc-gssd after domain-join creates keytab ([e313c0a](https://github.com/braincraftio/konductor/commit/e313c0af5104b93df252c677f918384f7f1cc30a))
* **domain:** use /etc/hostname instead of hostname command in sssd preStart ([6d81a88](https://github.com/braincraftio/konductor/commit/6d81a881da1e55757c28e685565737734aa7e025))
* **env:** comment out QCOW2_VM_CPUS override in example configs ([9f82ca0](https://github.com/braincraftio/konductor/commit/9f82ca0ff822e31582b26d01b93a2c33e60bb14d))
* **env:** expand XDG variables at runtime instead of build time ([eb200de](https://github.com/braincraftio/konductor/commit/eb200de415dbc50f2b530c15a56b32f578fe05aa))
* **envrc:** correct kubeconfig path to clusters/docker-dev ([b374ceb](https://github.com/braincraftio/konductor/commit/b374ceb3383a8f6b0af8bb612537d9cbabe17833))
* **envrc:** use offline mode for airgap VM at /opt/konductor ([855de25](https://github.com/braincraftio/konductor/commit/855de25422507ec3d16420d1e73edd584f325497))
* **env:** remove CI=true from interactive sessions, fix @{HOME} PAM syntax ([e724005](https://github.com/braincraftio/konductor/commit/e72400583d6126b5f2320a425015ee3bc8120b93))
* **env:** remove LANG/LC_ALL from shared env, prevent PATH duplication ([f87eb1a](https://github.com/braincraftio/konductor/commit/f87eb1ad6d4bc0528c91a166826dd0f1c1ed43e6))
* **env:** set projv-engprod/konductor as default image in flake env ([30bc9d3](https://github.com/braincraftio/konductor/commit/30bc9d3373bea9b8e5322955397383ad7ef2aae2))
* **flake:** drop nixpkgs follows on open-sesame input for cachix hits ([7f2ed83](https://github.com/braincraftio/konductor/commit/7f2ed8370bfbd1fbb3bc9bde6e721c9dc0dce712))
* **flake:** point nixvim to nixpkgs-unstable ([fb5ccf4](https://github.com/braincraftio/konductor/commit/fb5ccf484cdbc91afd5cb851dfe34a4458f9da57))
* **flake:** remove duplicate open-sesame input and revert usrbinkat merge artifacts ([60bbc0e](https://github.com/braincraftio/konductor/commit/60bbc0e0ea923fbe4a0efbd994a162bb99f8d79e))
* **flake:** restore github inputs for remote flake compatibility ([ce37ac9](https://github.com/braincraftio/konductor/commit/ce37ac9b596a699db10b49091dd42e84fc14144d))
* **flake:** restrict konductor/ci devshells and qcow2 to x86_64-linux ([31e0ea4](https://github.com/braincraftio/konductor/commit/31e0ea4a02a091f1afb401d1bc624c215011da39))
* **flake:** switch to claude-code-bin, add COLORTERM, fix vendor auto-run ([2e335c3](https://github.com/braincraftio/konductor/commit/2e335c39c6d954f5e1edca43dccee731eb19bb91))
* **flake:** use lambda system binding instead of deprecated stdenv.system ([fb3776e](https://github.com/braincraftio/konductor/commit/fb3776e77e134b91e6462a52d3975b84cec351e7))
* **forgejo:** use buildGoModule for forked runner ([5596efa](https://github.com/braincraftio/konductor/commit/5596efa830d1752b85c987fb326d13937818d276))
* **ghostty-web:** add robust path traversal protection ([4e5cf21](https://github.com/braincraftio/konductor/commit/4e5cf21a43d500ee8506febd758f6bf9e75114bf))
* **ghostty-web:** use NixOS-compatible shell path ([befdc1c](https://github.com/braincraftio/konductor/commit/befdc1c1b20861c64114f2c747ab7d9455111b4f))
* **git:** use system config instead of global to allow user overrides ([e538617](https://github.com/braincraftio/konductor/commit/e53861700c0df8151f350c37cc7bc0e43331e40a))
* **hm:** remove LD_LIBRARY_PATH from sessionVariables, deduplicate XDG_DATA_DIRS ([22eaed4](https://github.com/braincraftio/konductor/commit/22eaed44be2b85b50c1a155ac9710c44a2c1d7c8))
* **home-manager:** add LD_LIBRARY_PATH with stdenv.cc.cc.lib ([4e8e079](https://github.com/braincraftio/konductor/commit/4e8e079073dec4abee37b64c8a05247d84999725))
* include konductor env vars (OVMF_CODE, OVMF_VARS, DOCKER_BUILDKIT) in home-manager ([7088de0](https://github.com/braincraftio/konductor/commit/7088de0a7d2ff53151e3e6172adefc8faf4d4b34))
* include konductor self-hosting packages in home-manager module ([3395f5b](https://github.com/braincraftio/konductor/commit/3395f5b164d541afb6f89f31f4d7a6fe6582d29c))
* **init:** add home mount dependency to per-user service drop-ins ([5c2e49f](https://github.com/braincraftio/konductor/commit/5c2e49f50a6d41cafbee810bfb4686651161cb37))
* **konductor:** forgejo UID gap, cert chain, ttyd wrapper, tmpfiles ([5874a35](https://github.com/braincraftio/konductor/commit/5874a3522a6382acc388626e302d4ac71fe2885f))
* **konductor:** self-hosting build support ([0694ea6](https://github.com/braincraftio/konductor/commit/0694ea6464687284c0d3d8f69f74db9810165cd1)), closes [.#konductor](https://github.com/braincraftio/./issues/konductor)
* **kubevirt:** increase root disk to 120Gi and add cloud-init resize ([72ba39b](https://github.com/braincraftio/konductor/commit/72ba39b1b4db8b68ebf272b047004926be7ba5c7))
* **kubevirt:** systemd mount template and network routing bugs ([f09cd40](https://github.com/braincraftio/konductor/commit/f09cd40cc5953093297f079a29ad79fda25f3df8))
* **lint:** resolve all statix, deadnix, nixpkgs-fmt warnings ([928efb5](https://github.com/braincraftio/konductor/commit/928efb52d5b71bf9ecbfe8f32814fe14987998c3))
* **lint:** resolve all statix, deadnix, nixpkgs-fmt warnings ([1cd15d4](https://github.com/braincraftio/konductor/commit/1cd15d4744728bddc28cce64a16b8b5cc4ec8b95))
* **lint:** resolve statix, deadnix, and shellcheck warnings ([1a0ec67](https://github.com/braincraftio/konductor/commit/1a0ec673e932952e93e52ae6cba30abd6b46f10f))
* **lint:** use inherit syntax for pulumiPkg in cli.nix import ([ca8f946](https://github.com/braincraftio/konductor/commit/ca8f94602677f224487cbdc62fb1a53fb8824273))
* **modules,overlays:** add darwin platform guards for multi-platform support ([a3e7f57](https://github.com/braincraftio/konductor/commit/a3e7f576eed5fa7676c841b3af89ad704c375ad7))
* **modules:** disable NoNewPrivileges for admin web terminals ([be4700c](https://github.com/braincraftio/konductor/commit/be4700cf5b0a974cd01614348cc7125cd8d2ac5d))
* **modules:** exclude BASH_ENV from mkFullEnv to prevent fork bomb ([7f38853](https://github.com/braincraftio/konductor/commit/7f38853d7f9b6475aeaede4cf85c29cffc80a0bb))
* **modules:** override SSL_CERT_FILE in mkFullEnv for non-NixOS targets ([7b264a4](https://github.com/braincraftio/konductor/commit/7b264a4dcea4f14472878cd4408ef979da67688f))
* **modules:** pass catppuccinSources to common.mkPackages via flake input ([680d31a](https://github.com/braincraftio/konductor/commit/680d31a9c7c56979c574f32542e081066595debe))
* **mount:** add After=cloud-init.service to prevent udev vs write_files race ([e1d5acd](https://github.com/braincraftio/konductor/commit/e1d5acd9ee17c823c44966703db27676ee836557))
* **mount:** expand path abbreviations in konductor-mount template ([c3ee8ab](https://github.com/braincraftio/konductor/commit/c3ee8abe393ac3c7d916bc7cae1878967197e0f6))
* **neovim:** conditionally enable wl-copy clipboard on Linux only ([1fd00dd](https://github.com/braincraftio/konductor/commit/1fd00dd4d95fddaf9d455f4232d6184d5cd3c61f))
* **neovim:** prevent explorer from stealing focus on file open ([7d2d6ee](https://github.com/braincraftio/konductor/commit/7d2d6ee045da32da149d1b31fbda17d39a5eb589))
* **neovim:** remove explorer auto-open on file open ([08eb88d](https://github.com/braincraftio/konductor/commit/08eb88d6b660f0e08f38deb2aa71608d6a76b0e6))
* **neovim:** resolve C-b and C-o collisions with Claude Code CLI ([5ee830d](https://github.com/braincraftio/konductor/commit/5ee830d5c579d3fa68b4bd8ebbb64b3bc7ff65e6))
* **neovim:** resolve healthcheck errors and plugin initialization ([13e3146](https://github.com/braincraftio/konductor/commit/13e31462500afa4a20974bed4d4e248c09cae91a))
* **network:** replace netcat-gnu with libressl netcat ([7d5fdcf](https://github.com/braincraftio/konductor/commit/7d5fdcfc5e6b5686526fcf72de08b567e5862c93))
* **nix:** centralize nixos version and align nixvim to nixpkgs ([b893a3d](https://github.com/braincraftio/konductor/commit/b893a3dd43c56cbc3d2af52a4ddda9548feced7b))
* **nix:** hermetic XDG vars and markdownlint config ([6269367](https://github.com/braincraftio/konductor/commit/6269367611e6f06f27118ef9a94a9a3ad8ae4fdc))
* **nix:** pre-trust konductor flake and cachix substituters ([da2e356](https://github.com/braincraftio/konductor/commit/da2e3567445f149a166e2e060e5095935c68b0a0))
* **nix:** set download-buffer-size to 256MB ([7a5f3cf](https://github.com/braincraftio/konductor/commit/7a5f3cfb14424de2dc8a34a5cf4515bf666f177b))
* **nix:** use libguestfs-with-appliance for guestmount support ([bdd366b](https://github.com/braincraftio/konductor/commit/bdd366b7d1a30935b5845c431f33e5027d1f2843))
* **oci:** remove build-time cloud-init user and SSH credentials from shipped image ([4a8ec70](https://github.com/braincraftio/konductor/commit/4a8ec700b21a032be635abf476750f3a7645507f))
* **oci:** remove flake- prefix from QCOW2 provenance tags ([1b49137](https://github.com/braincraftio/konductor/commit/1b49137a71f5b9e1f97eacc7bee7604669d053f3))
* **oci:** show real-time nix build progress and reduce redundant builds ([268a471](https://github.com/braincraftio/konductor/commit/268a471a9df6e75db0e813756141d40ca3b6f316))
* **oci:** stop cloud-init services before nixos-rebuild to prevent failures ([51bba90](https://github.com/braincraftio/konductor/commit/51bba904a8165801e7c0f429b48c962ac015f9ba))
* **oci:** unify env vars to CONTAINER_REGISTRY/IMAGE/TAG, remove .env.oci.example ([af33ab2](https://github.com/braincraftio/konductor/commit/af33ab25b82185980fc8fb050f1b9186e32e672e))
* **oci:** use full hashes for OCI image tags, add flake lock tag ([8edce54](https://github.com/braincraftio/konductor/commit/8edce54061fc51ad099d893a284159c5d6ab91ac))
* **overlay:** add native lib buildInputs, remove musl/MSAL binaries ([a0e060e](https://github.com/braincraftio/konductor/commit/a0e060ea669e5dac84d316883e427685aa9a9cca))
* **overlay:** correct code-server tarball hash for fetchurl without unpack ([e1a3cbf](https://github.com/braincraftio/konductor/commit/e1a3cbf11441e5c0d7d6ced183a15367f11cfbad))
* **overlay:** disable lualine-nvim tests in nix sandbox ([5dc85b3](https://github.com/braincraftio/konductor/commit/5dc85b3e368a30a691de9d51436f079e81f311ce))
* **overlay:** override stale anthropic.claude-code VSIX hash ([8218efe](https://github.com/braincraftio/konductor/commit/8218efe606678fc5021420c26873cde5bad679d7))
* **overlay:** preserve .vsix filename in claude-code hash override ([9069032](https://github.com/braincraftio/konductor/commit/90690320603061407fc69bca348cbb5c2f078eb2))
* **overlay:** replace code-server source build with pre-built binary ([5f8ddb6](https://github.com/braincraftio/konductor/commit/5f8ddb6423e554dad596deaa0d05b9801872f362))
* **overlays:** add stripRoot=false to anthropic.claude-code fetchzip ([52a4785](https://github.com/braincraftio/konductor/commit/52a4785c26135c3974d8f187ba3f8bf9ed81df16))
* **overlays:** disable pipx tests broken on nixos-26.05 ([d3c7a8c](https://github.com/braincraftio/konductor/commit/d3c7a8cfdc73156ddb68228d03155ae4ce28d2a4))
* **overlays:** disable setproctitle tests on macOS Tahoe ([e13a5c1](https://github.com/braincraftio/konductor/commit/e13a5c1d1ab3dcedb50d062d7cbc5c172f9ecd6b))
* **overlays:** update anthropic.claude-code VSIX sha256 ([4d9c6ba](https://github.com/braincraftio/konductor/commit/4d9c6ba54905adbbb442edd6540f36d98ef0bed9))
* **overlays:** use fetchzip for anthropic.claude-code VSIX hash stability ([0615aa2](https://github.com/braincraftio/konductor/commit/0615aa233bc5d02a376e37fe59b839bad43aa1e7))
* **overlay:** update Claude Code VSIX hash for 2.1.92 ([8e5e65a](https://github.com/braincraftio/konductor/commit/8e5e65a7c352f58c9aa28fbb57fbb0f5b7969e73))
* **overlay:** update Claude Code VSIX hash for 2.1.96 ([47f6402](https://github.com/braincraftio/konductor/commit/47f64024fff6aafe252745479290b49362813280))
* **overlay:** update claude-code VSIX hash for 2.1.175 ([6791c96](https://github.com/braincraftio/konductor/commit/6791c96911653789b88ffe10b5fbe3649c7ed2e1))
* **overlay:** update claude-code VSIX hash for 2.1.185 ([758c23d](https://github.com/braincraftio/konductor/commit/758c23d230d8a21a932fa17702a9adc022535a04))
* **packages:** add netcat-gnu ([3b3c069](https://github.com/braincraftio/konductor/commit/3b3c0690af12498657d83e381f6cca191c5d7120))
* **packages:** bump docker 28 to docker_29 (28 marked insecure in nixpkgs) ([2f41ca1](https://github.com/braincraftio/konductor/commit/2f41ca10be2f615142973f446b259a1468ca1e6c))
* **packages:** remove duplicates from ide.nix that exist in default packages ([43b3de3](https://github.com/braincraftio/konductor/commit/43b3de3d6a2a288025cce2a3f3e89b7453ee778f))
* **packages:** remove linter/formatter duplicates from languages.nix ([62a8572](https://github.com/braincraftio/konductor/commit/62a8572b923eb6eedc597b7d9db366fdbacd9488))
* **packages:** remove standalone typescript from nodejsPackages ([67e21b3](https://github.com/braincraftio/konductor/commit/67e21b3f11761ce6efdc3f0c6271f8a7e870255d))
* **packages:** remove unwrapped tree from ide.nix to fix buildEnv collision ([19b526c](https://github.com/braincraftio/konductor/commit/19b526cfda7c88ffae32a05e109532d64fdf16e1))
* **packages:** resolve pyright buildEnv collision via lib.hiPrio on linters wrapper ([83bea5f](https://github.com/braincraftio/konductor/commit/83bea5f759961d6fb66ed1fd234867e7b8de1626))
* **pki,forgejo:** add missing PATH deps, remove stale registry, gate runner timer ([8fc87c7](https://github.com/braincraftio/konductor/commit/8fc87c79c6c1026edc22c699c341ba9200db5462))
* **pki:** add git to PATH for pki-vm and pki-signed systemd services ([496eb91](https://github.com/braincraftio/konductor/commit/496eb9184503c0fd7bc5bdf637f462486519b140))
* **pki:** add missing os import to cli.py ([953632e](https://github.com/braincraftio/konductor/commit/953632e8e11a0e84e5fd583caa3e594cbe5b3111))
* **pki:** add SSL_CERT_FILE to forgejo-runner for NixOS immutable trust store ([dbb6960](https://github.com/braincraftio/konductor/commit/dbb6960217042826f6d99ede787a0802327bf9ce))
* **pki:** align destination path with cert-manager naming ([9cbf7a6](https://github.com/braincraftio/konductor/commit/9cbf7a65d298134f321f30410f43d7af537d6101))
* **pki:** change hypervisor dir to 0755, add journalctl to runcmd ([211ab57](https://github.com/braincraftio/konductor/commit/211ab57d5a18b5810efc8cb639a4898a8e50cdce))
* **pki:** complete cert-manager naming alignment across all components ([7ca2742](https://github.com/braincraftio/konductor/commit/7ca27429ca6a221ede891762d9494dd03a86c649))
* **pki:** make konductor-pki-trust.service conditional on hypervisor CA ([2dfe9b4](https://github.com/braincraftio/konductor/commit/2dfe9b4cdd80925be66d6f7ff3996c875fb54068))
* **pki:** remove phantom CLUSTER_CA, single-file containerDisk ([671879c](https://github.com/braincraftio/konductor/commit/671879c0bc0d685bf23966d3574dfa0d8195b813))
* **pki:** replace silent provenance degradation with strict validation ([c89fa03](https://github.com/braincraftio/konductor/commit/c89fa03c139301475e75eb3e61ca395b009183c8))
* **pki:** split wildcard key permissions into separate systemd service ([29586a4](https://github.com/braincraftio/konductor/commit/29586a4979103a44e3499fe6db10c55ed4d5f9af))
* **pki:** suppress openssl checkend stdout in cert-precedence ([d96785b](https://github.com/braincraftio/konductor/commit/d96785b2f625c1d78da9060983e82e6b36cdb476))
* **pki:** use cert-manager naming convention for hypervisor mount ([5958fa9](https://github.com/braincraftio/konductor/commit/5958fa9d823a6b2fab1035b9de0b8216ab577508))
* **pki:** use issuer SKI directly for AKI instead of recomputing ([fd79d1d](https://github.com/braincraftio/konductor/commit/fd79d1d0e0a2073e4c170240afabfe68aa6087e2))
* **pki:** use python3.withPackages for cryptography in systemd services ([fb1abe2](https://github.com/braincraftio/konductor/commit/fb1abe2df692c3943aaa9ee1563795a0afd27a29))
* **pki:** use RequiresMountsFor to fix signed cert race condition ([d1813cb](https://github.com/braincraftio/konductor/commit/d1813cb2d9e259f742cc19d0e734042bbd4b9236))
* **pki:** vertically align systemd PKI chain with udev mount ordering ([2066a9f](https://github.com/braincraftio/konductor/commit/2066a9f634c4f773aeddbb5456fbef4bae5df9ab))
* **pki:** wait for cloud-init to complete mounts before cert signing ([181c38c](https://github.com/braincraftio/konductor/commit/181c38cbc3da8b97a8be162fa0098f89dc863785))
* **prettier:** add prettier-plugin-slidev for multi-frontmatter markdown ([8289e1c](https://github.com/braincraftio/konductor/commit/8289e1c6567bddb0d92916fbc2aedc76ed1449fb))
* **prettier:** replace local with plain variable for shellcheck SC2168 ([706314c](https://github.com/braincraftio/konductor/commit/706314ca00c25879b6a7a4ac852e2d4125c0a44d))
* **prettier:** split declare+assign to satisfy shellcheck SC2155 ([0885ade](https://github.com/braincraftio/konductor/commit/0885adefe94ff2aeb66a26bba5edaa57cfbe0741))
* **prettier:** use buildNpmPackage for prettier-plugin-slidev ([84aee9a](https://github.com/braincraftio/konductor/commit/84aee9af5f2b6c555442043a12de8e71cb38390f))
* **promote:** use PROMOTE_REGISTRY/PROMOTE_IMAGE instead of CONTAINER vars ([35a3029](https://github.com/braincraftio/konductor/commit/35a30299562660553d1939bead4bae633132281c))
* **provenance:** rename truncation properties, remove dead unknown guards ([c8ba8de](https://github.com/braincraftio/konductor/commit/c8ba8de01a381a8183d444cb0fb4cdeae9ca04e8))
* **proxy:** implement wrapper script for nix-daemon proxy configuration ([844b9fc](https://github.com/braincraftio/konductor/commit/844b9fcb004ed38d955d7d7c52be5a484592579c))
* **proxy:** restart nix-daemon after proxy.env is written by cloud-init ([2981ab7](https://github.com/braincraftio/konductor/commit/2981ab73186e3fa9ead4af6cdda3c73708627919))
* **proxy:** source proxy.env in bash shellInit for all shell types ([00e9292](https://github.com/braincraftio/konductor/commit/00e929204df3037060d693884e0d7aa6e550aa54))
* **pulumi:** build pyright from PyPI wheel for Pulumi typechecker ([8f1476e](https://github.com/braincraftio/konductor/commit/8f1476eb04977c1c7abe9665ca61e003f5c4c718))
* **pulumi:** don't add Python to PATH, only use via PULUMI_PYTHON_CMD ([dcc2bb4](https://github.com/braincraftio/konductor/commit/dcc2bb42bb408b4aa512d3b80621d4645c708666))
* **pulumi:** use grpcio instead of grpc package name ([6edc3bf](https://github.com/braincraftio/konductor/commit/6edc3bff35cbf1661457a48904103e6400f41363))
* **qcow2:** add /run/wrappers/bin to forgejo-runner PATH ([b177031](https://github.com/braincraftio/konductor/commit/b177031e7e3aaf3b460bfa16aed979fd9191bdfc))
* **qcow2:** add /sbin/ldconfig symlink for VS Code CLI ([15974fe](https://github.com/braincraftio/konductor/commit/15974fe1999445d0cdaeb071f90d201d899a8cee))
* **qcow2:** add dummy ldconfig for VS Code Remote SSH pre-flight ([b005ab6](https://github.com/braincraftio/konductor/commit/b005ab62f9fc7d17bd7a46d1dbd243f9e3e4454a))
* **qcow2:** add FHS symlinks for VS Code Remote SSH pre-flight checks ([1d2afb6](https://github.com/braincraftio/konductor/commit/1d2afb6ac9f5850c1e370823f520a7a14875615f))
* **qcow2:** add forgejo-runner proxy drop-in to konductor-proxy-setup ([fb53c1f](https://github.com/braincraftio/konductor/commit/fb53c1fcff524df4e99157ee2c0c911a62f45b2c))
* **qcow2:** add KUBECONFIG derivation to registry:trust task ([9e726c8](https://github.com/braincraftio/konductor/commit/9e726c8235a9f55236d5ef19dc5798ec46b88789))
* **qcow2:** add OVMF env vars for nested VM builds ([68fd3fb](https://github.com/braincraftio/konductor/commit/68fd3fbdbc168c5f9dc9bf12edcfac5f77f3ba47))
* **qcow2:** add QEMU boot order and remove duplicate workspace mount ([378a298](https://github.com/braincraftio/konductor/commit/378a298ec12c6a4eeec58ed16373845d6dfd96de))
* **qcow2:** add runner to wheel for guestfs sudo access ([d626a23](https://github.com/braincraftio/konductor/commit/d626a2360a92c38576438360bd69149ce0744a32))
* **qcow2:** allow sudo in ttyd web terminal (NoNewPrivileges=false) ([1f7f994](https://github.com/braincraftio/konductor/commit/1f7f9947654747c9b6f5a32daeaa65612de4e6ba))
* **qcow2:** apply all OCI tags in oci:container phase ([52c0a07](https://github.com/braincraftio/konductor/commit/52c0a07ecde50db23bbaa1f133ef867b72bbbffa))
* **qcow2:** cap inner build VM to 4 CPUs to prevent cluster starvation ([4dd76bf](https://github.com/braincraftio/konductor/commit/4dd76bf9031e7e18d12044ec37c6836a7ffde995))
* **qcow2:** check correct workflow status in runner-test ([4be5eab](https://github.com/braincraftio/konductor/commit/4be5eabcfb64ac1d26073c262758b54d42c6d67b))
* **qcow2:** clean up cloud-init modules and suppress 9p errors ([973ee3c](https://github.com/braincraftio/konductor/commit/973ee3c8970a62cd68760a2b7943f2e5f6a8caf3))
* **qcow2:** commit flake.lock and konductor-verify for clean build ([705dde9](https://github.com/braincraftio/konductor/commit/705dde986260c127ec0593d68b9f383f83985e73))
* **qcow2:** complete open-sesame integration for all user lifecycles ([80977d4](https://github.com/braincraftio/konductor/commit/80977d4e412683fe62b3286e867b3ec890df2ede))
* **qcow2:** consolidate reset into preflight and remove bashrc debug scaffolding ([e0b064e](https://github.com/braincraftio/konductor/commit/e0b064e8f20a70bc399ae623a9163fb7ddc9a820))
* **qcow2:** correct open-sesame launcher binary name to daemon-launcher ([1203cb4](https://github.com/braincraftio/konductor/commit/1203cb42a1357c56fb419bc787069fee23515867))
* **qcow2:** correct systemd after dependency for overlay service ([d9c7f6a](https://github.com/braincraftio/konductor/commit/d9c7f6abda43261039da1ba000bc6118e36b9700))
* **qcow2:** CoW overlay for nix store, skopeo push, custom registry auth ([efeeef3](https://github.com/braincraftio/konductor/commit/efeeef316a514ec90b2bab38748df0d1cc3d6283))
* **qcow2:** declarative DNS routing for docker-dev CoreDNS ([cc0f970](https://github.com/braincraftio/konductor/commit/cc0f9709811a03efcfdf802345a4a4ed057e8f90))
* **qcow2:** deduplicate after attr, use cloud-init.service dep for konductor-init ([33598e9](https://github.com/braincraftio/konductor/commit/33598e9eaf6ae2f829941786412b7545b16f9970))
* **qcow2:** disable includeBuildDependencies, remove virt-manager ([ce36674](https://github.com/braincraftio/konductor/commit/ce3667475a68e83f01405a26dfc4e9f3575cb0c8))
* **qcow2:** disable nixpkgs in registry to prevent 50k file closure bloat ([3ec3928](https://github.com/braincraftio/konductor/commit/3ec39287732dc7479d223e9b98e938c0fd5037f9))
* **qcow2:** Docker network conflict and systemd service improvements ([ee9d6d8](https://github.com/braincraftio/konductor/commit/ee9d6d86e39d44f49c535b76d6aa5c0225f40150))
* **qcow2:** enable offline nixos-rebuild with full build closure ([0cc46e5](https://github.com/braincraftio/konductor/commit/0cc46e5f334f36be8b908c0118688225076a4419))
* **qcow2:** escape nftables comment quotes for systemd parsing ([ce15c99](https://github.com/braincraftio/konductor/commit/ce15c99f2209b10b04a0e1b7ccda5e8e4e964865))
* **qcow2:** expose skopeo inspect errors in promote task ([5851d3e](https://github.com/braincraftio/konductor/commit/5851d3eae3af2215d48f4f4ced201f33d5890656))
* **qcow2:** force overwrite atuin config in home-manager ([3f769e4](https://github.com/braincraftio/konductor/commit/3f769e4e54c2f2ad3a84b5940cc49c8f78f7d871))
* **qcow2:** git bundle sync, serial console, validation pipeline ([8b6f9ba](https://github.com/braincraftio/konductor/commit/8b6f9ba0ffd7afbd3fc1afa0293529a6525b9245))
* **qcow2:** increase default VM memory from 8G to 16G ([d954548](https://github.com/braincraftio/konductor/commit/d954548b8c455958e17187f557070d265aafd729))
* **qcow2:** increase inner VM RAM and make host-nix substituter non-blocking ([89521c2](https://github.com/braincraftio/konductor/commit/89521c261d3595bcd764a0c004a739187c10f40b))
* **qcow2:** install services without auto-start, use nix build for pre-build ([477df10](https://github.com/braincraftio/konductor/commit/477df10176881428ffbd9bc78f520be210404847))
* **qcow2:** merge /run/konductor tmpfiles rule into existing declaration ([a15b561](https://github.com/braincraftio/konductor/commit/a15b561bec636d5e9659be34a27086e7ac62140a))
* **qcow2:** mount workspace before long-running tasks in cloud-init ([cd14133](https://github.com/braincraftio/konductor/commit/cd1413394657355e344674b4b57e3c60973a5df4))
* **qcow2:** move konductor-dynamic-ca-trust service into systemd.services block ([a3d9217](https://github.com/braincraftio/konductor/commit/a3d9217b36184c08d91bff6f3e1ebe6891128334))
* **qcow2:** pass systemd %i specifier as argument to scripts ([2b58dbf](https://github.com/braincraftio/konductor/commit/2b58dbf947bd49cd9f34d7a9d79b4c3c3d8b4b53))
* **qcow2:** preserve 9p host-store mount across VM lifecycle ([1dc9479](https://github.com/braincraftio/konductor/commit/1dc94796b2e9a4a099b44eaeb5622cdcc3465036))
* **qcow2:** prevent systemd deadlock in konductor-proxy-setup service ([c64772e](https://github.com/braincraftio/konductor/commit/c64772e914d08e05b5273b77c9cf1f91623421a6))
* **qcow2:** promote task WORKSPACE_ROOT paths and docker credential fallback ([9c9a56a](https://github.com/braincraftio/konductor/commit/9c9a56a801d60e09e85e20a4d8fc3e9bc2cf8c86))
* **qcow2:** provide full systemd.user.services definitions for open-sesame ([3c63a75](https://github.com/braincraftio/konductor/commit/3c63a75f38a01992ae39a8c24d5e2a5f0cd4b3ca))
* **qcow2:** remove automount from 9p host-store mount for overlay activation ([80b7420](https://github.com/braincraftio/konductor/commit/80b7420414946d1bf90d3a306eeb3898c8d3751f))
* **qcow2:** remove cloud-final.service hard dep from konductor-init ([fe1be15](https://github.com/braincraftio/konductor/commit/fe1be15150cb7a0dac9d69e733708e31b481803d))
* **qcow2:** remove duplicate anthropic.claude-code marketplace fetch ([6f4032b](https://github.com/braincraftio/konductor/commit/6f4032be559aefa9b7b8df98ba949b0badfc5564))
* **qcow2:** remove impure pathExists, point git directly to mounted CA ([38e0f4a](https://github.com/braincraftio/konductor/commit/38e0f4a43bd91530e16f5210f6be859658291883))
* **qcow2:** remove personal user leak from OCI cloud-init ([241cb25](https://github.com/braincraftio/konductor/commit/241cb254daa0e8d460601acdc8d392630f32394e))
* **qcow2:** replace /etc/skel symlinks with real-file derivation for cloud-init user provisioning ([ddeb64f](https://github.com/braincraftio/konductor/commit/ddeb64ff5f4b62b9d8d4d4692317f71bb0cbade6))
* **qcow2:** replace all cloud-final.service deps with cloud-init.service ([e0b1a66](https://github.com/braincraftio/konductor/commit/e0b1a66c93c563d4a679b6bb1edc78183fd441b5))
* **qcow2:** replace nixos-vscode-server with nix-ld for VS Code Remote SSH ([cedfee2](https://github.com/braincraftio/konductor/commit/cedfee2f6af466234fc8f00b61516c96f0934466))
* **qcow2:** resolve circular systemd dependency in konductor services ([492ca16](https://github.com/braincraftio/konductor/commit/492ca16635083143e5de782bffebbafba7fa622b))
* **qcow2:** resolve EnvironmentFile timing and PKI race conditions ([b4c334f](https://github.com/braincraftio/konductor/commit/b4c334fcc5f7003916a84d12cbc9b7a37654c5c8))
* **qcow2:** restore profile.d skel copy + runcmd home dir chown for cloud-init users ([3c61d1b](https://github.com/braincraftio/konductor/commit/3c61d1b40b41dda884a829f14989307c286a1d3f))
* **qcow2:** revert resolved options to pre-rename names ([70fe232](https://github.com/braincraftio/konductor/commit/70fe2324bef7179e262bbdba92c7dc73f51690da))
* **qcow2:** revert to user mode networking until passt available in image ([69ef549](https://github.com/braincraftio/konductor/commit/69ef5490a9f6b2696b24b0f84b98469db02e3e1e))
* **qcow2:** set BASH_ENV for non-interactive bash PATH ([6d95216](https://github.com/braincraftio/konductor/commit/6d95216b26922707e44ddd617cec0f2ce7e89aa1))
* **qcow2:** support 4-digit octal modes and standardize env conventions ([e39f395](https://github.com/braincraftio/konductor/commit/e39f3958fdcf20ac895d328e201a051c02a20af5))
* **qcow2:** support 4-digit octal modes and standardize env conventions ([b0f1741](https://github.com/braincraftio/konductor/commit/b0f1741a21eccef650b8e8b4ccd3e7f94fa9b945))
* **qcow2:** support 4-digit octal modes and standardize env conventions ([44e5925](https://github.com/braincraftio/konductor/commit/44e59250f724a9bd48ada3922bd11c0c75ad183d))
* **qcow2:** swap console= order so ttyS0 is primary serial output ([451d1c0](https://github.com/braincraftio/konductor/commit/451d1c09955dce4596ef53bbac57619446db1d2e))
* **qcow2:** sync open-sesame integration with v1.5.0 two-package model ([445013b](https://github.com/braincraftio/konductor/commit/445013bf93a0fc54ef00c294d5748737f0f2733e))
* **qcow2:** update claude-code vscode extension hash ([cb34b49](https://github.com/braincraftio/konductor/commit/cb34b495141929e4743adf2b9bce4d78d71116f0))
* **qcow2:** use --override-input for offline builds with vendored inputs ([4b58857](https://github.com/braincraftio/konductor/commit/4b588574a98e156f84b61c199222add407b877df))
* **qcow2:** use canonical bashrc from config/shell for Atuin support ([0ce7cc2](https://github.com/braincraftio/konductor/commit/0ce7cc245eae3c56706f4d086ec67b588efa2740))
* **qcow2:** use configurable password for Forgejo runner user ([bb8021e](https://github.com/braincraftio/konductor/commit/bb8021e7da3d84082a68715fec6327a858abf63f))
* **qcow2:** use environment.extraSetup to replace ldconfig ([1233a05](https://github.com/braincraftio/konductor/commit/1233a05ea629768331e507f22c1a0108bd21897d))
* **qcow2:** use full nix store paths for mount/mkdir/grep in nix-store-overlay ([a4b21d1](https://github.com/braincraftio/konductor/commit/a4b21d12090f674460394a5644a81ae9a408069d))
* **qcow2:** use full nix store paths in host-nix-store service ([2a875d7](https://github.com/braincraftio/konductor/commit/2a875d77ba7488fd149df511b2488580cae79401))
* **qcow2:** use glob expansion instead of find for sysfs virtio devices ([3651fe7](https://github.com/braincraftio/konductor/commit/3651fe74a2d9b3c62c8f185c4e921aa486c0e47e))
* **qcow2:** use KUBECTL_CONTEXT and correct kubeconfig path ([100cc96](https://github.com/braincraftio/konductor/commit/100cc967d1a9c7a6b31d35b46cae4bf897dd3cbc))
* **qcow2:** use nproc-2 for VM CPU allocation instead of hardcoded 4 ([be25461](https://github.com/braincraftio/konductor/commit/be2546137fd4ccf9efd0eb51a29817a343f8a5a0))
* **qcow2:** use security.pki.certificateFiles for dynamic CA trust ([ea15fe9](https://github.com/braincraftio/konductor/commit/ea15fe9d1686336418e0ab599210f2199dd8bb5b))
* **qcow2:** use static filename for build pipeline ([7a7103f](https://github.com/braincraftio/konductor/commit/7a7103f2198cabfbc86522804d181075fbca0765))
* **qcow2:** use sudo for git clone in vm sync ([d1fc1d6](https://github.com/braincraftio/konductor/commit/d1fc1d6a3b9a3f452add1001003c35458c8e9466))
* **qcow2:** use system.includeBuildDependencies for offline rebuild ([370f1db](https://github.com/braincraftio/konductor/commit/370f1dbfe434ec28593d0a5e5e23370840433732))
* **qcow2:** web terminal services run as kc2admin with expanded limits ([6fd8565](https://github.com/braincraftio/konductor/commit/6fd856531f1c12ba3568ecb003c5d0b190096e66))
* **qcow2:** workspace group-only validation and mask libvirt-guests ([418a392](https://github.com/braincraftio/konductor/commit/418a3923df52ca26db09e47e99c30a6999db8204))
* **qcow2:** WORKSPACE_ROOT preservation and runme environment isolation ([946084a](https://github.com/braincraftio/konductor/commit/946084a9fd5943d3fb97eddd387986b8b394fb2a)), closes [.#konductor](https://github.com/braincraftio/./issues/konductor)
* **restty-web:** use builtin theme API, fix internal API usage ([c0fa3bc](https://github.com/braincraftio/konductor/commit/c0fa3bca11ddc60485370ae29d79e14a6cec2299))
* **runner-test:** use braincraft org for test repo ([820e9ae](https://github.com/braincraftio/konductor/commit/820e9ae132e0abeae3390df81a294fd0eaa7dc5a))
* **runner:** add retry with backoff for forgejo runner registration ([0d5196c](https://github.com/braincraftio/konductor/commit/0d5196c8c5affebb9e9e17457847fb86536d3355))
* **runner:** add systemd race condition safeguards for forgejo-runner ([07a8199](https://github.com/braincraftio/konductor/commit/07a8199dfad2a8b8b5d0c75e410738e7cea80469))
* **rust:** add cargo-tauri + idiomatic lib.makeLibraryPath for runtime deps ([a51df87](https://github.com/braincraftio/konductor/commit/a51df876c3f109c9ca096c425b85d95433b28248))
* **rust:** use minimal profile to exclude rust-docs ([099eeb9](https://github.com/braincraftio/konductor/commit/099eeb974b06fedc8ad4465afa61a4e33d3a0d38))
* **shell:** add IDE agent terminal guards to prevent command hangs ([a24ebac](https://github.com/braincraftio/konductor/commit/a24ebac72bc88009f6d44ebc37769c1d6ee99953))
* **shell:** cat wrapper uses plain cat for heredocs and pipes ([0dc6c90](https://github.com/braincraftio/konductor/commit/0dc6c90d2f1e3df659b8602faa83c999146b7e92))
* **shell:** export BASH_ENV for non-interactive shell hermetic config ([02b7b1b](https://github.com/braincraftio/konductor/commit/02b7b1b8cda70bc8cd30b0a4d3f8169114c637b1))
* **shell:** handle combined short flags in grep wrapper and add .rgignore ([eb84f13](https://github.com/braincraftio/konductor/commit/eb84f13d8ba63486e99478f7463fbb8f3c99ff49))
* **shell:** move atuin init to .bashrc for interactive shell context ([7f69b4d](https://github.com/braincraftio/konductor/commit/7f69b4db75ed24b27d0c90556260d207f7e5c810))
* **shell:** remove IN_NIX_SHELL guard on direnv hook ([6faae85](https://github.com/braincraftio/konductor/commit/6faae85698eb9f9dc0c89d6112097631169630c7))
* **shell:** remove IN_NIX_SHELL guard on direnv hook ([fbd04de](https://github.com/braincraftio/konductor/commit/fbd04de55838529927beeb90130d2c0d53432e94))
* **shell:** remove ssh wrapper that blocked user config ([140e9b9](https://github.com/braincraftio/konductor/commit/140e9b9c6e46f8c890d772683fef97adb99be3c0))
* **shell:** skip /etc/profile on macOS to preserve Nix PATH ordering ([c4cc69d](https://github.com/braincraftio/konductor/commit/c4cc69deae0de6cf6b882438a4884cace8358660))
* **shell:** skip /etc/profile on macOS to prevent path_helper from breaking PATH ([a29d461](https://github.com/braincraftio/konductor/commit/a29d461ed1dedb340b55a159f4ba05f9cb5d820f))
* **shell:** source /etc/profile in bash_profile for proxy env vars ([7bfdf58](https://github.com/braincraftio/konductor/commit/7bfdf58a792cbc1949baa3246948bbfa366c89e7))
* **shell:** source hm-session-vars.sh in bash_profile ([5ec84f5](https://github.com/braincraftio/konductor/commit/5ec84f53ab337ed9d530228f4625550e28dbb0bf))
* **shell:** unalias cat/grep after sourcing user bashrc ([7070254](https://github.com/braincraftio/konductor/commit/707025428d1c8acf263997d5b0575604c986b810))
* **shell:** use bashInteractive for dirspell and complete support ([18ca2d3](https://github.com/braincraftio/konductor/commit/18ca2d33d9e44990d1acf16a005ae3c911e9910a))
* **starship:** silence error on dumb terminals ([4c9c3fd](https://github.com/braincraftio/konductor/commit/4c9c3fde6e657101ce2cf899f1761b5756661267))
* **starship:** silence error on dumb terminals ([70d1d4c](https://github.com/braincraftio/konductor/commit/70d1d4cab9d39b798ed094964d9a8ce901601919))
* **theme:** implement aurora style guide for sidebar toggle and global opaque surfaces ([c6ea4c1](https://github.com/braincraftio/konductor/commit/c6ea4c124df0a3e33a526c32a9293fd2849e0ff8))
* **tmux:** disable resurrect pane content capture and trim process list ([ee0e88b](https://github.com/braincraftio/konductor/commit/ee0e88b0a10284a68bef7be4e2b47fdbc1b702a9))
* **tmux:** emit plain OSC 52, remove DCS passthrough wrapping ([6b8a045](https://github.com/braincraftio/konductor/commit/6b8a0452852b2d134c992ab75145214d5a62ce57))
* **tmux:** replace platform clipboard tools with OSC 52 universal clipboard ([acb7152](https://github.com/braincraftio/konductor/commit/acb7152c182d6f047a82b59c5fcefd346f4d1fc8))
* **tmux:** write OSC 52 to /dev/tty instead of stdout ([96fc767](https://github.com/braincraftio/konductor/commit/96fc7673fdcbc68a08d8816b47fc4b6592b0cfdc))
* **tree:** comprehensive GNU tree flag support with deduplication ([df9e6c9](https://github.com/braincraftio/konductor/commit/df9e6c9cd9bda14001f209cc28dcd269c1186ce4))
* **tree:** translate GNU tree flags to eza equivalents ([4140629](https://github.com/braincraftio/konductor/commit/41406291e55ec752740dae5755e05cd7b45336d1))
* **ttyd:** correct font variant selection, add OSC 52 clipboard handler ([609f144](https://github.com/braincraftio/konductor/commit/609f14466b80857d41581a0e86241aa84d933372))
* **ttyd:** prefer local font over embedded, add font-display swap ([ab44304](https://github.com/braincraftio/konductor/commit/ab44304b32e8018d3a55e0ae2d2c399ad621d9ac))
* **ttyd:** use NixOS-compatible shell path ([bb3a47c](https://github.com/braincraftio/konductor/commit/bb3a47ca210300c1342d1cf43e6cfbf67f7a641f))
* **ui:** resolve contrast issues in DataFlowDiagram output tags ([c8b158a](https://github.com/braincraftio/konductor/commit/c8b158a0a6a8d9b00927a13ad82ffa5e8bd9eb76))
* **users:** swap uids so kc2admin is 1000 for host compatibility ([ceedae7](https://github.com/braincraftio/konductor/commit/ceedae7d8d52fc4ea6b33301855182c6b67c1502))
* **validate:** use projv-engprod as Forgejo repo owner in runner test ([9f38fff](https://github.com/braincraftio/konductor/commit/9f38fffd11b45f9c9caa033b147b776c3eb6ba5f))
* **vendor:** read from committed flake.lock, prevent lock file modification ([2ff9327](https://github.com/braincraftio/konductor/commit/2ff932777fbe340858d2829271395401b54451fc))
* **versions:** set stateVersion to 25.11 for home-manager compatibility ([d829b89](https://github.com/braincraftio/konductor/commit/d829b890aa9625075fefa54c10da0f26460a3611))
* **workflow:** fail validation when SSH key missing ([e2746c4](https://github.com/braincraftio/konductor/commit/e2746c4afd0346834388b37f04935f0a293fcc15))
* **www:** add sharp dependency for image optimization in CI ([8a54c6d](https://github.com/braincraftio/konductor/commit/8a54c6d517e49ece2e013b159321d723cd9c5fef))
* **www:** correct comment in paths helper ([a32b161](https://github.com/braincraftio/konductor/commit/a32b16170a3684ac6b28e44a4656bd97c9856c38))
* **www:** use GitHub Pages project site URL with base path ([99cd45a](https://github.com/braincraftio/konductor/commit/99cd45aa09d76dbc6bb1a72a4aeb593d9c60d216))

### Performance

* **packages:** disable wrangler — 122K files in node_modules bloats closure ([d0cd7b9](https://github.com/braincraftio/konductor/commit/d0cd7b91764ce07dcb5b885876e93572a2315f86))
* **qcow2:** replace cptofs with in-VM file copying via virtiofs ([b418aaa](https://github.com/braincraftio/konductor/commit/b418aaa506b6ab6253f04a7042f5925080b5a295))

### Reverts

* **shell:** remove macOS PATH hack from bash_profile ([6f41d33](https://github.com/braincraftio/konductor/commit/6f41d3377c3e79ee5337ae7f4d93409f30347adb))

### Documentation

* add opencode automation guide ([84b8714](https://github.com/braincraftio/konductor/commit/84b871472b0272f83f678731936d3e8a521e67ff))
* add project instructions for AI assistance ([8cf18fe](https://github.com/braincraftio/konductor/commit/8cf18feedc85a9f579525e79617447b1ab88d9d2))
* add VM development workflow and clarify SSH config ([446279c](https://github.com/braincraftio/konductor/commit/446279c6cba6b1b5031116db67e1e7d4f9327ff1))
* **claude-code:** add harness CLAUDE.md and discovery skill ([1b23ded](https://github.com/braincraftio/konductor/commit/1b23dedb1f97f0643a103cd6d3a14863a1978855))
* **claude-code:** add tree depth doctrine to discovery skill ([16e94e0](https://github.com/braincraftio/konductor/commit/16e94e03e77c22b94f528b3bde54aabede704028))
* **claude-code:** document settings layering and provider config ([79303ce](https://github.com/braincraftio/konductor/commit/79303ced533df64cd6ff9fe6d42ba01ac3ee0f2e))
* enhance CLAUDE.md and system prompt with scope, test, and verification disciplines ([4e54219](https://github.com/braincraftio/konductor/commit/4e54219dcccb0027d4a450b48a5795e4fa885939))
* **github:** add authentication guide ([6779ead](https://github.com/braincraftio/konductor/commit/6779ead12a778b26e7e535f81575ce0105e99170))
* **opencode:** enhance git-commit skill with v1.0.0 spec and detailed ceremony ([34fa16c](https://github.com/braincraftio/konductor/commit/34fa16c5dac6c8b2d8e08fbb133b6f59e1f87aa3))
* **qcow2:** add boot sequence architecture and cloud-init NixOS guide ([23e5a98](https://github.com/braincraftio/konductor/commit/23e5a98872fc1fcf857ee4e37bb6807690404532))
* **qcow2:** add cloud-init configuration guide ([e095a48](https://github.com/braincraftio/konductor/commit/e095a48d34217c023dbc2114194bf799fb6d5701))
* **qcow2:** add ff system enumeration to build pipeline ([94db362](https://github.com/braincraftio/konductor/commit/94db36244c982c38106134900cf4b21ca2414488))
* **qcow2:** add index, prerequisites, usage documentation ([60e1c0e](https://github.com/braincraftio/konductor/commit/60e1c0ef9b6964d2cbea19949ab9e63c97baea9b))
* **qcow2:** add three-tier QEMU launch commands ([f3bdeda](https://github.com/braincraftio/konductor/commit/f3bdedafcd3481ce096517194449c35ef1ff9700))
* **qcow2:** add UPDATE.md for live VM updates ([c004543](https://github.com/braincraftio/konductor/commit/c004543f8743f08b3c0a6b437e75217bd9c1f304))
* **qcow2:** add validate-services task for web terminal health checks ([b1ed6b0](https://github.com/braincraftio/konductor/commit/b1ed6b0fe2891ae145a93e3fddf925697aec32b1))
* **qcow2:** add VERIFY.md for build provenance verification ([b705a40](https://github.com/braincraftio/konductor/commit/b705a40d2d7ada0329f8b432e410daa008ed544b))
* **qcow2:** format BUILD.md tables and escape markdown ([61cf1b7](https://github.com/braincraftio/konductor/commit/61cf1b7dbe4506cc57dbafb265de68dc049ae23f))
* **qcow2:** restructure BUILD.md with phase-based organization ([700ec1e](https://github.com/braincraftio/konductor/commit/700ec1edebf361fa10076344b599263f23f21e60))
* **qcow2:** use NixOS-compatible shell path in runme frontmatter ([f4aff6f](https://github.com/braincraftio/konductor/commit/f4aff6f6e56b66158605be2f865173b3a2c6b666))
* **readme:** add comprehensive project documentation ([6d0fd46](https://github.com/braincraftio/konductor/commit/6d0fd46ad327812b3ab6f90cc793b683cc251279))
* **readme:** add nix registry as primary usage path ([2e6ae69](https://github.com/braincraftio/konductor/commit/2e6ae693e55c8ff130a258301954f17273670d6f))
* **readme:** fix lix install and update version references ([602c3cd](https://github.com/braincraftio/konductor/commit/602c3cdf4b5b425ba0e8f6760ef3ed6da948b7d8))
* **readme:** fix qcow2 instructions for nix store permissions ([a9f9977](https://github.com/braincraftio/konductor/commit/a9f99775b6d6a2db17387304c8fc87c886def483))
* **readme:** remove marketing fluff ([48f84ec](https://github.com/braincraftio/konductor/commit/48f84ecee8b6cf21f60ad44778d2e55a68693343))
* **readme:** update QCOW2 section with konductor shell and copy-friendly blocks ([c4a6976](https://github.com/braincraftio/konductor/commit/c4a697673c6033ab16a26503d399804b7fb6d927)), closes [konductor#konductor](https://github.com/braincraftio/konductor/issues/konductor) [.#full](https://github.com/braincraftio/./issues/full)
* **runme:** add lint and format documentation ([9bccace](https://github.com/braincraftio/konductor/commit/9bccace5c7456d18579fbf137ea928aa1e251329))
* **runme:** add nix flake operations documentation ([9080fea](https://github.com/braincraftio/konductor/commit/9080fea6f9cd2ff98f6c0d3535743719c237ad27))
* **runme:** add setup documentation and fix example block pollution ([d2f7410](https://github.com/braincraftio/konductor/commit/d2f7410b885aaa023db1cf0b93c43315ef6b8e68))
* **runme:** refactor BUILD.md with DRY pattern and update RUNME.md ([a294b4e](https://github.com/braincraftio/konductor/commit/a294b4e600ce982f33bb25460b07302a3d979e4d))
* source-verified README shell specifications and IDE tooling ([800c2ae](https://github.com/braincraftio/konductor/commit/800c2aed89a5417dc818b69c9ce26cce46b4ec83))
* update CLAUDE.md to current architecture and add maintainer operating model ([b22ec24](https://github.com/braincraftio/konductor/commit/b22ec24f75a8e4f84751704899c117a8d5f241ee))
* update neovim dashboard screenshot ([ba876bc](https://github.com/braincraftio/konductor/commit/ba876bc054897d08b07cfd2ff5ea7deeeabc09c4))

### Refactoring

* **ci:** modularize pipeline into docs/ci/ with parallel build+platform ([72930ad](https://github.com/braincraftio/konductor/commit/72930adb18515c4702013a492b4b42c397c16eca))
* **ci:** replace nested runme-in-runme with --all --tag pipeline ([6ffa460](https://github.com/braincraftio/konductor/commit/6ffa46086c446bfe4dc96881cbfba3b0834e38e1))
* **config:** align org identity and defaults to containercraft ([037c9d8](https://github.com/braincraftio/konductor/commit/037c9d89f284f74eebae65697ebae70de836f962))
* **config:** enforce hermetic wrapper pattern across all tools ([27f57eb](https://github.com/braincraftio/konductor/commit/27f57eb129809a42cf49d1a6f191235c97267120))
* **devshells:** accumulative shell chain, merge CI into konductor ([e491224](https://github.com/braincraftio/konductor/commit/e491224d0e974a3df4b4472b5fe7b7e4e8606756))
* **devshells:** use UV_PROJECT_ENVIRONMENT for venv activation ([5422dd6](https://github.com/braincraftio/konductor/commit/5422dd631b91183982bb7dc3227e838326d2e172))
* **flake:** canonical github: URLs + standalone OCI pipeline ([b1f4173](https://github.com/braincraftio/konductor/commit/b1f41734633abad161ddc514efb90d6e0fc57014))
* **forgejo:** use flake input for runner source ([de60951](https://github.com/braincraftio/konductor/commit/de60951e235cf9173b93635afdfaa8a2999489fb))
* **kubevirt:** consolidate kustomize v2 with disk optimizations and instance overlays ([bfec23c](https://github.com/braincraftio/konductor/commit/bfec23cf60f935b780929b2d1f012e9eef19eea5))
* **kubevirt:** migrate from OVS to Linux bridge for nested virtualization ([e54349a](https://github.com/braincraftio/konductor/commit/e54349af682a0692d879ee33e55ff9f35422fe2e))
* migrate stdenv.is* to stdenv.hostPlatform.is*, add flake sourceInfo ([06111e6](https://github.com/braincraftio/konductor/commit/06111e661f0d63d9860fdf12d4554cf92ae10c0e))
* **neovim:** migrate to flat nixvim architecture with snacks.nvim ([65a9c6b](https://github.com/braincraftio/konductor/commit/65a9c6bad9db218cbb3dc450d9f48db7b35f2cf9))
* **neovim:** nixfmt-rfc-style -> nixfmt (deprecated alias) ([58a040f](https://github.com/braincraftio/konductor/commit/58a040fa3031fa0c1758a3080331461fb7a65502))
* **neovim:** reorganize ai keymaps and fix checkhealth warnings ([b90f3ce](https://github.com/braincraftio/konductor/commit/b90f3cee5150790224f67eb3bed90966163e95f2))
* **neovim:** streamline config and enhance snacks.nvim integration ([9c74140](https://github.com/braincraftio/konductor/commit/9c741403aa104012af5d0c80b8ec018d9e08da51))
* **provenance:** remove all hash truncation from tags and display ([ad9e4a4](https://github.com/braincraftio/konductor/commit/ad9e4a468678cccbf2e407f0fc8a52ff6dd0451b))
* **qcow2:** consolidate programs config and apply formatting ([1114d71](https://github.com/braincraftio/konductor/commit/1114d714d10ef8032e8014739d131c59f60f47b2))
* **qcow2:** remove nixos-generators, use native nixpkgs image building ([c5e3605](https://github.com/braincraftio/konductor/commit/c5e3605ae611fe6b06046102bf8b2d092cc63bcd))
* **qcow2:** replace nix store overlay with substituter pattern ([54f8d0f](https://github.com/braincraftio/konductor/commit/54f8d0f53cdc207d427ad3e9997fef1777dbc0e2))
* **qcow2:** streamline BUILD.md for clarity and CI/CD ([18876a4](https://github.com/braincraftio/konductor/commit/18876a44a60ec2f77e20dd6adbf2f5d333710179))
* **services:** remove singleton modules, add ghostty template, update port bases for 500-user scale ([d72c27d](https://github.com/braincraftio/konductor/commit/d72c27d8b085400cd6d1c2eb841cf77a8cd09a96))
* **shell:** replace static ssh/starship configs with Nix wrappers ([c4e6b4b](https://github.com/braincraftio/konductor/commit/c4e6b4b0741a99914aecc6e0bb415174e634eb6c))
* **shell:** simplify atuin init to single source of truth ([27eb132](https://github.com/braincraftio/konductor/commit/27eb132c20032aaf33b58a1ace51bb888178aab7))
* **www:** centralize internal links with href() path helper ([4f8a5c9](https://github.com/braincraftio/konductor/commit/4f8a5c9950166365ff24faafafbe37e830f084c8))

### CI/CD

* add GitHub Actions CI with braincraftio cachix binary cache ([b3771d6](https://github.com/braincraftio/konductor/commit/b3771d6763c6dc8c29ff2e4cdcf7e1ca5a5ddf3f))
* add release workflow, reusable nix build, and CONTRIBUTING.md ([fb7e7cd](https://github.com/braincraftio/konductor/commit/fb7e7cd5dd33951139a0ebf9a3c21a44c5fcf252))
* **www:** add GitHub Pages deployment workflow for konductor.sh ([031297e](https://github.com/braincraftio/konductor/commit/031297ef96ddcc3cc9d2cbc30c745129e0c9d154))
