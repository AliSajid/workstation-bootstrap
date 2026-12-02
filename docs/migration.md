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
- Zsh configuration (`dotfiles/zshrc`, `dotfiles/zshenv`,
  `dotfiles/p10k.zsh`), deployed as symlinks via the native `[dotfiles]`
  resource. See "Zsh" below.

## Zsh

Source: `migration_data/zsh-config/zsh_combined.txt` (old `.zshenv`,
`.zshrc`, and Oh My Zsh `custom/aliases.zsh` / `custom/custom_vars.zsh`).

The previous Mac used the Oh My Zsh framework with a starship prompt. The
new configuration uses **zinit** with **powerlevel10k** and loads only the
Oh My Zsh libs/plugins it needs as single-file snippets. This was a
deliberate framework and prompt change, not a raw copy.

### Deployment and ownership

- `dotfiles/zshrc` -> `~/.zshrc`, `dotfiles/zshenv` -> `~/.zshenv`,
  `dotfiles/p10k.zsh` -> `~/.p10k.zsh`, all symlinks.
- zinit is cloned by `[bootstrap.repos]` to
  `~/.local/share/zinit/zinit.git` (zinit's default, outside the repo).
  `.zshrc` falls back to cloning it if a shell starts before bootstrap.
  Plugins and snippets are downloaded by zinit on first interactive start.
- mise activation is in `dotfiles/zshrc` (`mise activate zsh`); mise only
  manages the shims block in `~/.zprofile` (`zprofile = "shims"`).
- `~/.zshenv` stays minimal: `~/.local/bin` on PATH (for mise),
  `XDG_CONFIG_HOME`, and cargo's env.
- `p10k.zsh` is wizard output (nerdfont-v3 mode), so the terminal needs a
  Nerd Font; fonts are not yet managed here.

### Old -> new mapping

| Old (Oh My Zsh) | New |
| --- | --- |
| framework libs | `OMZL::git`, `OMZL::key-bindings`, `OMZL::directories` + explicit `setopt`/`zstyle` |
| plugins `git`, `python`, `terraform`, `brew`, `macos` | `OMZP::` snippets (`macos` also fetches its `music`/`spotify` files) |
| plugin `z` | `agkozak/zsh-z` (same `~/.z` data file) |
| plugin `rust` | dropped; `rustup`/`cargo` completions come from Homebrew site-functions (added to `fpath` by `OMZP::brew`) |
| plugin `ssh-agent` (with `agent-forwarding yes`) | dropped: gpg-agent is the SSH agent, and global forwarding is not wanted |
| plugins `starship`, `aliases`, `mise` | p10k; aliases ported inline; `mise activate` |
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
- `NVIM_APPNAME=nvim-kickstart` and the `vim`/`vimdiff`/`nvimc` aliases:
  deferred to the Neovim migration. Until then `nvim` uses `~/.config/nvim`.
- PATH entries for Homebrew `llvm`, `/usr/local/sbin`, and texlive 2026
  (machine-specific), and the legacy Android `tools` dirs.
- `ZSH_COMPDUMP` (it referenced an undefined `$ZDOTDIR`).
- Optional tools used by aliases (`bottom`, `prettyping`, `tldr`, `arf`,
  `direnv`, `sccache`, `granted`) are not installed by the baseline yet;
  the aliases are inert until they are. Only `eza` was added.
- The Homebrew `shellenv` line in `~/.zprofile` is still unmanaged.

### Deferred

- `dotfiles/gitconfig` and `dotfiles/gitignore_global` are not yet
  deployed via `[dotfiles]` because the target already has regular files
  at those locations; deploying them as symlinks would clobber existing
  state. Revisit when the target is clean or the files are reconciled.

## To review later

- WezTerm
- Neovim
- SSH configuration
- GPG configuration
- macOS preferences
- LaunchAgents
- larger Homebrew application inventory
- mise-managed development tools
- fonts
- repositories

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
