# Migration notes

## Source machine

The previous Mac used:

- macOS username: `aimami`
- home directory: `/Users/aimami`

## Target machine

The new workstation uses:

- macOS username: `asimami`
- home directory: `/Users/asimami`

The repository must not encode either home-directory path.
Use `$HOME`, `~`, or paths relative to the repository instead.

## Deliberately not migrated

- Nix / Determinate infrastructure
- institutional management software
- arbitrary `launchctl` state
- application caches
- generated development environments
- stale Homebrew services
- hard-coded `/Users/aimami` paths
- application preference databases unless explicitly selected later

## Migrated as configuration

- Git configuration
- global Git ignore
- small workstation package baseline
- mise shell activation
- verification task
- Git configuration dependencies: `delta` (pager), `git-lfs`
  (required filter), `gnupg` (provides `gpg` for commit signing),
  and `hk` (git hooks via `mise x hk`).
  These are required by the already-migrated `dotfiles/gitconfig`, so
  the baseline installs them even though they were not in the original
  six-package baseline.
- Zsh configuration (`dotfiles/zshrc`, `dotfiles/zshenv`) and the
  starship prompt config (`dotfiles/config/starship.toml`), deployed as
  symlinks via the native `[dotfiles]` resource. See "Zsh" below.

## Zsh

Source: `migration_data/zsh-config/zsh_combined.txt` (old `.zshenv`,
`.zshrc`, and Oh My Zsh `custom/aliases.zsh` / `custom/custom_vars.zsh`).

The previous Mac used the Oh My Zsh framework with a starship prompt. The
new configuration replaces the framework with **zinit** and loads only the
Oh My Zsh libs/plugins it needs as single-file snippets. The prompt stays
**starship**, with the old `~/.config/starship.toml` migrated unchanged.
(A brief switch to powerlevel10k was reverted: starship is the prompt.)

### Deployment and ownership

- `dotfiles/zshrc` -> `~/.zshrc`, `dotfiles/zshenv` -> `~/.zshenv`,
  `dotfiles/config/starship.toml` -> `~/.config/starship.toml`, all
  symlinks.
- zinit is cloned by `[bootstrap.repos]` to
  `~/.local/share/zinit/zinit.git` (zinit's default, outside the repo).
  `.zshrc` falls back to cloning it if a shell starts before bootstrap.
  Plugins and snippets are downloaded by zinit on first interactive start.
- mise activation is in `dotfiles/zshrc` (`mise activate zsh`); mise only
  manages the shims block in `~/.zprofile` (`zprofile = "shims"`).
- `~/.zshenv` stays minimal: `~/.local/bin` on PATH (for mise),
  `XDG_CONFIG_HOME`, and cargo's env.
- starship is installed by `brew:starship` and initialized as the last
  line of `.zshrc` (guarded on the command existing). Its config uses Nerd
  Font glyphs, so `brew-cask:font-fira-code-nerd-font` is installed too:
  FiraCode Nerd Font is what the old WezTerm config used, and the migrated
  WezTerm config sets it (see "WezTerm" below).
- `starship.toml.bak` (an older variant with commented-out jj modules) was
  not migrated; the live config already keeps the jj modules commented.
- A Mac that already has `~/.config/starship.toml` as a regular file makes
  bootstrap refuse to replace it. Compare it with the repo copy, then run
  `mise bootstrap --force-dotfiles` once if nothing local needs keeping.

### Old -> new mapping

| Old (Oh My Zsh) | New |
| --- | --- |
| framework libs | `OMZL::git`, `OMZL::key-bindings`, `OMZL::directories` + explicit `setopt`/`zstyle` |
| plugins `git`, `python`, `terraform`, `brew`, `macos` | `OMZP::` snippets (`macos` also fetches its `music`/`spotify` files) |
| plugin `z` | `agkozak/zsh-z` (same `~/.z` data file) |
| plugin `rust` | dropped; `rustup`/`cargo` completions come from Homebrew site-functions (added to `fpath` by `OMZP::brew`) |
| plugin `ssh-agent` (with `agent-forwarding yes`) | dropped: gpg-agent is the SSH agent, and global forwarding is not wanted |
| plugins `starship`, `aliases`, `mise` | `starship init zsh`; aliases ported inline; `mise activate` |
| `zsh-syntax-highlighting` | `fast-syntax-highlighting`; `fzf-tab` added |
| `ENABLE_CORRECTION`, `HYPHEN_INSENSITIVE` | `setopt correct`, completion `matcher-list` |
| `alias X='$(brew --prefix)/bin/Y'` | `alias X=Y`, each defined only if `Y` is installed |
| granted `assume` alias + `fpath` | guarded alias; `$HOME/.granted/...` fpath entries if present |
| terragrunt `complete -C /Users/aimami/...` | `complete -C terragrunt` (found on PATH, so mise versions work); also terraform |
| `ANDROID_HOME`, `NDK_HOME=$(ls ...)` | set only if `~/Library/Android/sdk` exists; newest NDK picked by glob |
| `/Users/aimami/.bun/_bun` | `$HOME/.bun/_bun` |

Plugin git aliases (`gst`, `gl` = `git pull`, ...) are used as Oh My Zsh
defines them; a hand-written set that changed `gl` to `git log` was
removed. `git_develop_branch` still returns `next`.

### Intentionally not migrated

- `alias rm='rm -rv'` (recursive by default). Kept `rm -i` instead.
- `alias ctags=...`: Homebrew's `ctags` already wins on PATH.
- `NVIM_APPNAME=nvim-kickstart` and the `nvimc` (NvChad) alias: the
  Neovim config now lives at the default `~/.config/nvim`, so no app name
  is needed (see "Neovim"). `vim`/`vimdiff` are plain aliases for `nvim`.
- PATH entries for Homebrew `llvm`, `/usr/local/sbin`, and texlive 2026
  (machine-specific), and the legacy Android `tools` dirs.
- `ZSH_COMPDUMP` (it referenced an undefined `$ZDOTDIR`).
- Optional tools used by aliases (`bottom`, `prettyping`, `tldr`, `arf`,
  `direnv`, `sccache`) are not installed by the baseline yet; the aliases
  are inert until they are. `eza` was added to base and `granted` to the
  `cloud` layer.
- The Homebrew `shellenv` line that used to live in `~/.zprofile` is now
  managed in `dotfiles/zshenv`: a guarded loop runs `brew shellenv` from
  whichever standard prefix (`/opt/homebrew`, then `/usr/local`) exists, so no
  single prefix is hard-coded.

## WezTerm

Source: the live `~/.config/wezterm` on the validation Mac (its own Git
repository, `AliSajid/wezterm`, last commit "redo the complete config for
ultimate integration with neovim"). It is newer than the old-Mac snapshot
in `migration_data/config/wezterm/`, which still had a hard-coded
`/opt/homebrew` PATH override and no leader key.

Deployed as `dotfiles/config/wezterm/{wezterm.lua,keys.lua}` ->
`~/.config/wezterm/`, per-file symlinks (so WezTerm's runtime files never
land in the repo). `brew-cask:wezterm` installs it.

Cleanup while migrating:

- `key_tables.lua` merged into `keys.lua`. Its copy-mode and search-mode
  tables were WezTerm's defaults copied out verbatim (apart from redundant
  Shift variants), so they were dropped; the defaults apply. Only the
  custom `resize_pane` table remains.
- Copy mode was unreachable (default bindings are disabled and nothing
  bound `ActivateCopyMode`); added `Leader [`.
- `Leader s` / `Leader v` were the reverse of Neovim's `:split` / `:vsplit`
  (and of their own comments). Now `s` stacks panes and `v` places them side
  by side, matching Neovim.
- `Alt-s` ("save workspace and window") built the window-save action
  without running it; it now performs both saves.
- Removed: the Windows-only `launch_menu.lua` (launcher still lists
  workspaces/domains), Windows process names in the close-confirmation
  list, the `Alt-Shift-L` duplicate of `Leader f`, and the explicit
  `JetBrains Mono` / `Noto Sans` fallbacks (WezTerm bundles fallbacks;
  Noto Sans was never installed).
- Color scheme `Catppuccin Frappé (Gogh)` -> built-in `Catppuccin Frappe`,
  the same palette Neovim's `catppuccin-frappe` uses.
- `update-right-status` -> `update-status` (the current event name).
- Not migrated: `selene.toml`, `vim.toml` (Neovim lint settings that do not
  apply to WezTerm) and `.stylua.toml` (format with
  `stylua --indent-type Spaces --indent-width 2 --call-parentheses None`).
- The resurrect.wezterm plugin is downloaded by WezTerm on first start
  (runtime state, unpinned); saved sessions are not migrated.

WezTerm/Neovim key contract (implemented on both sides; see "Neovim"):

- Leader stays Ctrl-Space, which shadows Neovim's `<C-Space>`. Neovim opens
  completion with `<C-n>` instead.
- Ctrl-h/j/k/l are unbound in WezTerm, so the shell keeps them. In Neovim,
  smart-splits.nvim maps them and continues into WezTerm panes at Neovim's
  edges via `wezterm cli`. Shell panes use `Leader h/j/k/l`.
- Starship's palette is `catppuccin_macchiato` while WezTerm and Neovim use
  Frappé; left as-is.

Existing machines: bootstrap refuses to replace the regular files in
`~/.config/wezterm`. Review them, then run `mise bootstrap --force-dotfiles`.
The old `key_tables.lua`, `launch_menu.lua`, and `.git` stay behind and must
be removed by hand (`keys.lua` from this repo replaces the old require).

## Neovim

The Neovim config stays in its own repository,
[`AliSajid/asimami.nvim`](https://github.com/AliSajid/asimami.nvim)
(a kickstart.nvim derivative), cloned by `[bootstrap.repos]` to
`~/.config/nvim`. It is not vendored here: it has its own history and CI.

Version chosen: the newest work, which existed only on the validation
Mac as `~/.config/nvim-config.zip` (unpushed). It continues the
`neovim/agent-backed-migration` branch: lazy.nvim replaced by Neovim
0.12's built-in `vim.pack` (lockfile `nvim-pack-lock.json`) and
`lua/custom` renamed to `lua/asimami`. It was committed onto that branch,
keeping `after/queries` and the repo's dotfiles, which the zip lacked.
Not chosen: the `personal` branch (lazy.nvim, what the old Mac ran) and
its uncommitted edits in `migration_data/` (`R_app = 'arf'`, lockfile).

Changes made for this workstation (in asimami.nvim):

- smart-splits.nvim owns Ctrl-h/j/k/l (WezTerm contract above);
- completion is opened with `<C-n>`; `<C-Space>` kept for other terminals.

Bootstrap provides `neovim`, `tree-sitter` (base `[tools]`;
nvim-treesitter's main branch compiles parsers with it, plus a C compiler
from the Xcode Command Line Tools), `lazygit`, `ripgrep`, and `fd`. The default app name is used,
so `NVIM_APPNAME` must not be set; the old `nvim-kickstart` data dirs are
not reused.

Verified headless with isolated XDG dirs: 75 plugins install, the
`catppuccin-frappe` colorscheme loads, no startup errors, Ctrl-h/j/k/l
resolve to smart-splits.

Known gaps:

- Mason installs ~55 LSP servers/tools on first start; many need
  node/python/go from the `dev` layer. `bacon-ls`, `shellharden`, `nil`, and
  `haskell-debug-adapter` failed in the headless test (not investigated;
  they build from Rust/Nix/Haskell sources, and only Rust is in `dev`).
- `telescope-fzf-native` needs a `make` build step that `vim.pack` does not
  run; telescope falls back silently.
- `arf`/`radian` (R console for R.nvim) belong to a future `datasci` layer.
- `ref` tracks the `neovim/agent-backed-migration` branch. Once it is merged
  into `personal`, point `ref` there.
- NvChad (`config/nvim-nvchad`, alias `nvimc`) was an alternative and is not
  migrated.

## Global mise config

Source: the validation Mac's `~/.config/mise/config.toml` (and
`settings.toml`). It is a newer superset of `migration_data/mise-config.toml`
(newer pins, plus aqua, Quarto, pre-commit, yamllint, hugoblox, pkl), so it
was used as-is; the old dump only confirmed history.

Layout decision: the repository root became mise's global config directory
(`mise bootstrap --config-dir .` links `~/.config/mise` to the checkout).
`mise.toml` was renamed to `config.toml`. The root (rather than a `mise/`
subdirectory) was chosen because dotfile `source` paths resolve from the
config directory: a subdirectory would have produced links through
`~/.config/mise/../dotfiles`. Verified end-to-end with a throwaway `HOME`:
the link, dotfile links, `--save-env`, and later runs without `-E` work, with
no trust prompt.

Where things went:

- `[settings]` (no asdf/vfox/ubi backends, experimental, python idiomatic
  version files, no bytecode compile, GitHub credentials via
  `gh auth token`) -> base `config.toml`. `settings.toml` only repeated
  `experimental = true` and was dropped.
- All 22 remaining tools, pins unchanged -> `config.dev.toml`.
- `hk` was declared in both (pinned `1.58.1` globally, `latest` in the
  repo); it is needed by `dotfiles/gitconfig`, so it stays in base as
  `latest`.
- `tree-sitter` was declared globally and had just been added to base as
  `brew:tree-sitter-cli` for Neovim; it is now one base `[tools]` entry
  (`latest`), and the Homebrew package was removed.
- Profile `personal-mac = ["dev"]` in `miserc.toml`.
- The verify task became `workstation:verify` (base) and
  `workstation:verify:dev`; global tasks are visible in every project, so
  they are namespaced.

Cut-over on an existing machine (not done on the validation Mac, which
will be wiped): compare and move `~/.config/mise` aside, then run the
bootstrap command from `README.md` step 2.

## SSH

Source: the live `~/.ssh/config` on the validation Mac. The repository is
public, so the managed file (`dotfiles/ssh/config`) holds only hosts that are
safe to publish; everything else is kept out of Git.

Deployed as `~/.ssh/config` via `mode = "copy"` with `permissions = "0600"`
(not a symlink): ssh refuses a group/world-writable config, and a symlink into
the repo would be world-readable. The file starts with `Include config.d/*`,
so private hosts live in the untracked `~/.ssh/config.d/` and are backed up
with the SSH keys, not in Git.

Host decisions (the user confirmed which hosts are still in use):

- `github.com`, `gitlab.com`, `bitbucket.org` (User `git`, the YubiKey
  identity, `IdentitiesOnly yes`): kept in the managed file.
- A private research server: its hostname is not safe to publish, so it lives
  in `~/.ssh/config.d/` (local, untracked). The old `ForwardAgent`/
  `RemoteForward` of the gpg-agent socket to it was dropped; forwarding is
  configured per-host in `config.d/` only where it is actually needed.
- An institutional account: dropped; it is institutional/application-managed
  and not part of the personal workstation.
- A one-off CTF target: dropped; it is a one-off target, not durable
  workstation intent.
- A personal host: dropped.
- The old `Host *` block (`ForwardAgent yes`, `StrictHostKeyChecking no`):
  rejected outright — global agent forwarding and disabled host-key checking
  are security weaknesses, not intent. Host-key checking stays at OpenSSH's
  default (ask on first connection).

The SSH agent is gpg-agent (YubiKey), wired up in `~/.zshrc`; it replaces the
Oh My Zsh `ssh-agent` plugin (see "Zsh").

## GPG

`~/.gnupg/gpg-agent.conf` is managed by the repo as a Tera template
(`dotfiles/gnupg/gpg-agent.conf`, `mode = "template"`). It enables
`enable-ssh-support` so gpg-agent is the SSH agent, and points
`pinentry-program` at `{{ system_brew_prefix }}/bin/pinentry-mac` — the
machine-specific Homebrew prefix is rendered at apply time, so no absolute
prefix is hard-coded. `brew:pinentry-mac` is installed by base. The file is
copied with `0600` and the `~/.gnupg` directory is declared `0700`
(`[bootstrap.directories]`), which gpg requires. Keyrings, `trustdb.gpg`, and
`private-keys-v1.d` are never managed here; they are re-created on each
machine from their own secure source.

## YubiKey tooling

`brew:ykman` and `brew:ykpers` are installed by base. The `ykpers` formula was
disabled upstream (2026-11-22), but its Cellar still ships the
`ykpersonalize`, `ykchalresp`, and `ykinfo` binaries — just not a `ykpers`
binary. So `workstation:verify` checks `ykpersonalize` (the binary the Cellar
actually provides) rather than `ykpers`; the `brew:ykpers` declaration is kept
so the formula's binaries are installed.

## Homebrew services

The old Mac's `brew services list` (`migration_data/brew-services.txt`)
showed five services, all in status `none` (not running): `podman`, `tor`,
`transmission-cli`, `unbound`, `zellij`. None was a running daemon, so none
is managed by bootstrap. No `[bootstrap.services]` entry is added.

`tor` is installed as a Homebrew formula by the `dev` layer
(`config.dev.toml`), but it is not started as a service; run it on demand.
`transmission-cli` is installed by the `media` layer; likewise not started.
If a service is later wanted running at login, add it under
`[bootstrap.services]` in the layer that installs its formula.

## macOS preferences

The old Mac's `defaults` dump (`migration_data/mac-defaults.txt`, ~88k lines)
was searched group by group; only deliberately set, non-default scalars are
declared, each with a comment in `config.toml` explaining its effect. The
remaining keys in every domain were defaults, per-app text-editing state,
window positions, recent-items lists, or system-managed runtime state, so they
are not migrated. mise ignores these sections on Linux, so they live in base.

- **Dock** (`com.apple.dock`): `show_recents = false` (hide the "recent apps"
  section), `tilesize = 57` (icon size; default 48), and `wvous-br-corner = 14`
  (a bottom-right hot corner, declared as a `defaults_entries` row so it does
  not replace the whole domain).
- **Finder** (`com.apple.finder`): `preferred_view_style = "list"` (list view
  instead of the default icon view).
- **Keyboard / key repeat**: `fn_state = true` (F1-F12 act as standard function
  keys) and `press_and_hold = false` (a held key repeats instead of offering
  accents), plus `KeyRepeatEnabled = 1` in `com.apple.Accessibility` (a
  `defaults_entries` row, since mise's keyboard sub-table does not cover it).
- **Trackpad**: `tap_to_click = false` (tap-to-click disabled) and
  `com.apple.trackpad.scaling = "0.875"` in `NSGlobalDomain` (faster scroll;
  default 0.5, a `defaults_entries` row).
- **Mouse**: `com.apple.mouse.scaling = "2.5"` in `NSGlobalDomain` (fastest
  pointer speed; default 0.5, a `defaults_entries` row). The per-device
  `com.apple.AppleMultitouchMouse` blocks are runtime state the system manages,
  so they are not declared.
- **Screenshots** (`com.apple.screencapture`): `showsClicks = true` (show the
  mouse pointer in screenshots; off by default).
- **General** (`NSGlobalDomain`): `NSQuitAlwaysKeepsWindows = 1` (keep windows
  open when an app quits), `AppleSpacesSwitchOnActivate = 1` (switch to an app's
  space when its Dock icon is selected), and `AppleScrollerPagingBehavior = 1`
  (jump to the top/bottom when scrolling past an edge).
- **Login window** (`com.apple.loginwindow`): no durable intent. The domain was
  empty in one place and held only runtime/system-managed keys elsewhere
  (`MiniBuddyLaunch`, a window frame, `TALLogoutReason`,
  `TALLogoutSavesState`, `oneTimeSSMigrationComplete`), so nothing is declared.

## jj (Jujutsu)

`jj` was installed as `brew "jj"` on the old Mac
(`migration_data/Brewfile.old` L304). It is a mise tool, so the `dev` layer
declares it as `jj = "latest"` in `[tools]` rather than a Homebrew formula.
Its config (`migration_data/config/jj/config.toml`) is fully portable: the
`user.name`, `user.email`, and `signing.key` match the reviewed
`dotfiles/gitconfig`, so it is deployed as a plain symlink
(`dotfiles/config/jj/config.toml` → `~/.config/jj/config.toml`) with no
templating. The starship jj modules in `dotfiles/config/starship.toml`
(L198–238) remain commented out; jj is not yet a prompt module.

## gh (GitHub CLI)

`gh` is installed by base (`brew:gh`). Only `config.yml`
(`migration_data/config/gh/config.yml`) is migrated: it holds the protocol
(`https`), the prompt setting, and the `co: pr checkout` alias, all portable.
It is deployed as a plain symlink (`dotfiles/config/gh/config.yml` →
`~/.config/gh/config.yml`). `hosts.yml` is **never** migrated: it holds
per-host authentication state, so each machine re-authenticates with
`gh auth login`.

## lazygit

`lazygit` is installed by base (`brew:lazygit`) and is used by the Neovim
config. Its config on the old Mac
(`migration_data/config/lazygit/config.yml`) is empty (0 bytes), so there is
no portable configuration to migrate. No dotfile is deployed; lazygit runs
with its built-in defaults.

## bat

`bat` is installed by base (`brew:bat`). Its config
(`migration_data/config/bat/config`) and the four Catppuccin themes it
references (`migration_data/config/bat/themes/`) are migrated as per-file
symlinks: `dotfiles/config/bat/config` → `~/.config/bat/config` and each
`Catppuccin *.tmTheme` → `~/.config/bat/themes/`. Per-file links keep bat's
own runtime files out of the repository. The config selects `Catppuccin Latte`
(a light theme) inside a dark terminal stack (WezTerm/Neovim Frappé, starship
Macchiato); this is the old Mac's intent and is preserved as-is, not changed.
The `--style` line keeps its original `numbers,changes,header,grid` value even
though its comment says "but no grid"; the inconsistency is from the source and
is left untouched.

## k9s

`k9s` was installed as `brew "k9s"` on the old Mac
(`migration_data/Brewfile.old` L314). It is a Homebrew formula, so the `cloud`
layer declares it as `brew:k9s` in `[bootstrap.packages]`. Its config
(`migration_data/config/k9s/config.yaml`) and resource aliases
(`migration_data/config/k9s/aliases.yaml`) are migrated as per-file symlinks:
`dotfiles/config/k9s/config.yaml` → `~/.config/k9s/config.yaml` and
`dotfiles/config/k9s/aliases.yaml` → `~/.config/k9s/aliases.yaml`. Per-file
links keep k9s's own runtime files (screen dumps, clusters, contexts) out of
the repository. The old config's `screenDumpDir` pointed at a hard-coded home
path (`/Users/aimami/Library/Application Support/k9s/screen-dumps`) and is
runtime state, so it is dropped; k9s recreates its dump directory on demand.
The empty `migration_data/config/k9s/skins/` directory is skipped. No
`clusters/`, contexts, or tokens were present, so nothing credential-bearing is
migrated.

## karabiner

`karabiner-elements` was installed as `cask "karabiner-elements"` on the old
Mac (`migration_data/Brewfile.old` L619). Its config
(`migration_data/config/karabiner/karabiner.json`) is small and portable: one
"Default profile" remapping caps_lock to left_control when combined with other
keys and to escape when pressed alone, with the menu-bar item hidden and a
virtual HID keyboard set to ansi. Two `complex_modifications/*.json` templates
duplicate or vary that same caps_lock rule. The config is macOS-only, and no
`macos` platform layer exists yet. It is **not migrated**: the user chose to
skip it, so no cask or dotfile is declared and no `macos` layer is created. If
the caps_lock remap is wanted later, re-add `brew-cask:karabiner-elements` and
`~/.config/karabiner/karabiner.json` in a `macos` layer (or Phase 4 macOS
defaults). The `automatic_backups/` directory is runtime state and is not
migrated.

## topgrade

`topgrade` was installed as `brew "topgrade"` on the old Mac
(`migration_data/Brewfile.old` L528). Its config
(`migration_data/config/topgrade.toml`) is portable (no paths or credentials),
and `migration_data/config/topgrade.d/` is empty. It is **not migrated**: the
user chose to skip it, so no formula or dotfile is declared. Its `only` list
(`system`, `emacs`, `rustup`, `brew_cask`, `brew_formula`, `shell`,
`containers`, `myrepos`, `tldr`) overlaps with `mise bootstrap --upgrade` for
the brew steps, and the remaining steps (system updates via Software Update,
rustup, shell, containers, myrepos, tldr, emacs) are not part of this
workstation's managed state. If a unified upgrade command is wanted later,
re-add `brew:topgrade` and `~/.config/topgrade.toml`, trimming the brew steps
to avoid double-upgrading.

## tmux / zellij

`tmux` (`migration_data/Brewfile.old` L524), `zellij` (L568), and
`tmuxinator` (L526) were installed on the old Mac. Their configs are portable:
`tmux/tmux.conf.local` is the gpakosz template (no machine-specific paths),
`zellij/config.kdl` is portable keybinds, and `tmuxinator/pwd.yml` is just the
default template (a vim/guard/rails example, not a real project). They are
**not migrated**: the user chose to skip both, so no formula or dotfile is
declared. Both are terminal multiplexers that overlap with WezTerm's panes and
workspaces, which base already provides. If a multiplexer is wanted later,
re-add `brew:tmux` (or `brew:zellij`) plus its config; `tmuxinator` is not
worth migrating on its own.

## nushell

`nushell` was installed as `brew "nushell"` on the old Mac
(`migration_data/Brewfile.old` L406). Its config
(`migration_data/config/nushell/config.nu`, `env.nu`) is portable (no paths or
credentials). It is **not migrated**: the user chose to skip it, so no formula
or dotfile is declared. Nushell is a secondary shell; the base layer uses zsh
(zinit + starship), so a second shell is not part of this workstation's managed
state. If it is wanted later, re-add `brew:nushell` plus
`~/.config/nushell/config.nu` and `env.nu`.

## clojure

**Not migrated.** `clojure` has no Homebrew formula on the old Mac; the
language itself is a mise tool, but its only mise backend is
`vfox:jdx/vfox-clojure`, and base sets `disable_backends = ["asdf", "vfox",
"ubi"]` (`config.toml`). With vfox disabled the tool cannot install, so
`workstation:verify:dev` could never pass. The user chose to drop it: the
`clojure = "latest"` declaration, its `deps.edn` / `tools/tools.edn` dotfiles,
and the `clojure` entry in the `workstation:verify:dev` loop were all removed
from the `dev` layer. `migration_data/config/clojure/.cpcache/` is a runtime
cache and was never migrated. If Clojure is wanted later, re-add the tool and
its config, and enable the vfox backend (or find another install path).

## mpv

`mpv` has no Homebrew formula or cask on the old Mac, and
`migration_data/config/mpv/` is empty. There is nothing to migrate.

## vale

`vale` was installed as `brew "vale"` on the old Mac
(`migration_data/Brewfile.old` L540). Its config
(`migration_data/config/vale/.vale.ini`) is portable, but
`migration_data/config/vale/vale-styles/` is empty. It is **not migrated**: the
user chose to skip it, so no formula or dotfile is declared. If it is wanted
later, re-add `brew:vale` plus `~/.config/vale/.vale.ini` and a styles
directory.

## rstudio

`rstudio` has no Homebrew cask on the old Mac. Its config
(`migration_data/config/rstudio/rstudio-prefs.json`) is **not migrated**: it
hard-codes `/Users/aimami/...` paths and carries an institutional
`document_author` ("CDRL"), so it is application-managed/institutional state
that must not be overridden. If RStudio is wanted later, install it and let it
generate a fresh prefs file.

## R

`R` was installed as `brew "r"` on the old Mac
(`migration_data/Brewfile.old` L464). Its config directories
(`migration_data/config/R/marginaleffects/`, `rsconnect/accounts/`,
`rsconnect/servers/`) are all empty. There is nothing to migrate.

## LaunchAgents

`migration_data/launch-agents.txt` lists 13 user LaunchAgents. None is a
personal job, so nothing is declared via `[bootstrap.macos.launchd]`:

- **App-managed** (recreated by the app on install, not durable intent):
  `com.mathworks.mathworksservicehost.agent`,
  `com.valvesoftware.steamclean`, `gnupg.gpg-agent`,
  `gnupg.gpg-agent-symlink`, `keybase.kbfs`, `keybase.service`,
  `keybase.updater`, `org.git-scm.git.daily`, `org.git-scm.git.hourly`,
  `org.git-scm.git.weekly`.
- **Homebrew services** (Task 2.3 decided "manage none"):
  `homebrew.mxcl.emacs-plus@28`, `homebrew.mxcl.emacs-plus@31`,
  `homebrew.mxcl.postgresql@14`.

`global_launch_agents.txt` and `global_launch_daemons.txt` are vendor/system
units (Adobe, Citrix, Jamf, Microsoft, GPGTools, xquartz) and are not ours.

## To review later

- repositories
- VS Code extensions: deferred. `migration_data/Brewfile.old` lists 9
  `vscode` entries (L662–670: catppuccin theme/icons, mise-vscode,
  remote-ssh/remote-ssh-edit/remote-explorer, swdc-vscode,
  code-spell-checker, even-better-toml), but the triage table in
  `docs/inventory/homebrew.md` ("VS Code extensions") lists a different,
  disjoint set of 9 language-tooling extensions (cpptools, rust-analyzer,
  golang.go, ms-python.python, ms-python.vscode-pylance, sumneko.lua,
  redhat.vscode-yaml, dbaeumer.vscode-eslint, esbenp.prettier-vscode).
  The two sets do not match, and no `visual-studio-code` cask is present in
  the Brewfile, so the app itself is not managed here. Reconcile the triage
  rows against the Brewfile and decide whether to manage extensions (and the
  VS Code cask) in a later task before applying them.

## Pre-wipe checklist (Task 5.1)

Status as of the last review: **not ready to wipe.** Items 1 and 3 are
blocked on the user; the rest pass.

1. `migration_data/` backed up outside Git — **BLOCKED.** The directory
   exists (338M, gitignored, not on the remote). Per `AGENTS.md` the agent
   must not back it up itself; the user must confirm the backup.
2. `asimami.nvim` committed/pushed; ref correct — **OK.** `config.toml`
   points `~/.config/nvim` at `neovim/agent-backed-migration`, which exists
   on the remote (SHA `5af44282`). No local clone exists yet (only a
   `--dry-run` has run), so there is nothing local to push.
3. `main` contains everything; pushed — **NOT SATISFIED.** 51 commits on
   `feat/add-more-configuration` are not in `main`, and `main` itself is 4
   commits ahead of `origin/main` (unpushed). Requires the Task 0.1 merge,
   which the user has not authorized.
4. Dry run and both verify tasks pass, apart from documented conflicts —
   **OK.** `mise -E personal-mac bootstrap --dry-run` reports only the
   expected "refusing to overwrite existing files" error (the documented
   pre-existing dotfile conflicts). `workstation:verify:dev` passes. Base
   `workstation:verify` fails only on `~/.config/nvim/init.lua`, which is
   environmental: the `[bootstrap.repos]` clone has not run, so the file
   does not exist yet.
5. README bootstrap steps match `config.toml` and `miserc.toml` — **OK.**
   The `personal-mac` profile, the `--from`/`--from-dir`/`--config-dir`/
   `--save-env` flags, and `min_version 2026.9.12` all match.

The user chose to record this status and stop rather than merge or confirm
the backup. Items 1 and 3 must be cleared before the validation Mac is wiped.

## Migration rule

The old Mac is an archaeological source, not the specification.

Classify old state as:

1. intentional workstation configuration;
2. project-specific configuration;
3. credential/secret material;
4. generated state;
5. institutional/application-managed state; or
6. obsolete state.

Only the first category belongs here by default.
