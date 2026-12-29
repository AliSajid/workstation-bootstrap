# workstation-bootstrap

Declarative, reproducible configuration for my machines, applied with
[mise](https://mise.jdx.dev) bootstrap.

This repository describes the machines I intend to have, not an archive of a
particular Mac. A fresh machine should reach its intended state from a clean
OS install, mise, and this repository alone.

The repository **is mise's global configuration**: bootstrap links
`~/.config/mise` to the checkout, so its settings, tools, and tasks apply in
every directory. It is composable: a small shared **base** plus opt-in
**layers** that each machine selects (see [Layers](#layers)). Today it covers
a macOS personal workstation; Linux support comes later.

## Bootstrap a fresh Mac

> **A bare `mise bootstrap` is not the entry point.** This repository *is*
> mise's global config, so its `config.toml` is loaded only after
> `~/.config/mise` is linked to the checkout. On a machine that already has a
> real `~/.config/mise` directory, a bare `mise bootstrap` reads that stale
> directory instead of the repository and appears to do nothing. Always use
> the `--from … --config-dir .` form below. To diagnose (and optionally fix)
> this, run `scripts/preflight.sh` from the checkout.

1. Install the Xcode Command Line Tools (C compiler and `make`, needed for
   Neovim's treesitter parsers and source builds), then mise (2026.9.12 or
   newer, see `min_version` in `config.toml`):

   ```sh
   xcode-select --install
   curl https://mise.run | sh
   ~/.local/bin/mise --version
   ```

2. Clone this repository, link it as the global mise config, select a
   profile, and apply it. `--from` clones the repository (and offers to
   install `git` if it is missing); `--config-dir .` links `~/.config/mise`
   to the checkout; `--save-env` remembers the profile for later runs:

   ```sh
   ~/.local/bin/mise -E personal-mac bootstrap --dry-run \
     --from https://github.com/AliSajid/workstation-bootstrap.git \
     --from-dir ~/workstation-bootstrap --config-dir .
   ~/.local/bin/mise -E personal-mac bootstrap --save-env \
     --from https://github.com/AliSajid/workstation-bootstrap.git \
     --from-dir ~/workstation-bootstrap --config-dir .
   ```

3. Open a new terminal, then check the result:

   ```sh
   mise bootstrap status
   mise run workstation:verify       # base layer
   mise run workstation:verify:dev   # dev layer
   ```

4. Re-authenticate tools manually; no credentials are stored here (for
   example `gh auth login`, GPG/SSH keys from their own secure source).

For an unattended run, add `--yes`. Bootstrap is safe to repeat: parts that
already match are left alone, and later runs use the saved profile without
`-E`. To pick up repository changes, run `mise bootstrap --update` (it
fast-forwards the linked checkout, then applies).

### Switching an existing machine over

`--config-dir` only links `~/.config/mise` if it is missing, empty, or
already the link. On a machine with an existing global mise config, first
compare it with `config.toml` / `config.dev.toml`, move it aside (for
example `mv ~/.config/mise ~/.config/mise.pre-bootstrap`), then run step 2.
Existing regular files at dotfile targets make bootstrap stop; review them,
then add `--force-dotfiles` once.

`scripts/preflight.sh` automates this check: it detects a non-symlink
`~/.config/mise`, prints the exact move-aside and link commands, and with
`--apply` moves the stale directory aside (never deleting it). Run it from
the checkout before step 2.

## Layers

Each layer is a mise config environment, one file in the repository root:

| Layer | File | Contents |
| --- | --- | --- |
| base | `config.toml` | Always loaded. mise settings, shell (zsh/zinit/starship), Git, core CLI packages (incl. GNU coreutils/findutils/gawk/gnu-sed/gnu-tar/grep/make/wget/tree, gcc, bash), YubiKey tooling (age-plugin-yubikey, ykman, ykpers), bitwarden-cli, WezTerm, Neovim, `hk`, `tree-sitter`, base verification. |
| `dev` | `config.dev.toml` | Global default language runtimes (go, java, python, node, rust, perl, uv), developer CLIs (signing, supply chain, lint, docs), plus mise tools (opencode, graphite, pandoc, scorecard, gitleaks, cocogitto, cfssl, mkcert), Homebrew packages (llvm, flock, nmap, tor, bacon), and casks (claude-code@latest, meld, sublime-text, synalyze-it-pro, jetbrains-toolbox). |
| `gui` | `config.gui.toml` | Personal GUI applications (casks only, no CLI): appcleaner, betterzip, firefox. |
| `datasci` | `config.datasci.toml` | Data-science tooling: `vivify` (jannis-baum/tap), `apache-arrow-glib`, and casks netlogo, quarto, ollama-app. |
| `cloud` | `config.cloud.toml` | Cloud and Kubernetes tooling: mise tools `granted`, `trivy`; Homebrew `auth0` (auth0/auth0-cli tap), casks gcloud-cli, multipass, session-manager-plugin, and `k9s` (with `~/.config/k9s/` config and aliases). |
| `gaming` | `config.gaming.toml` | Games and runtime deps: `freeciv`, `sdl2-compat`, `libslirp`, and casks dosbox, gog-galaxy, renpy, spatterlight. Installs apps, not save data. |
| `media` | `config.media.toml` | Media and metadata tooling: mise tools `exiftool`, `yt-dlp`, Homebrew `qpdf`, `transmission-cli`, and cask transmission. |

Profiles are named sets of layers in `miserc.toml`:

| Profile | Layers |
| --- | --- |
| `personal-mac` | base + `dev` |

A machine's selection is saved in the untracked `miserc.local.toml`
(`--save-env`). Change it by re-running bootstrap with another `-E` and
`--save-env`. Machine-local overrides go in `config.local.toml` (also
untracked).

Planned layers, created when a task needs them: Linux platform layers.
See `AGENTS.md` for the layer rules.

## What is managed today

Base:

- mise settings (no plugin backends; GitHub auth via `gh auth token`);
- a CLI package baseline via Homebrew (`[bootstrap.packages]`);
- Zsh: `~/.zshrc` and `~/.zshenv` (zinit plugins), with zinit cloned to
  `~/.local/share/zinit/zinit.git`;
- the starship prompt and `~/.config/starship.toml`, plus FiraCode Nerd Font
  for its glyphs;
- WezTerm and `~/.config/wezterm/` (`wezterm.lua`, `keys.lua`), set to
  FiraCode Nerd Font and Catppuccin Frappé to match Neovim. Leader is
  Ctrl-Space; see the header of `dotfiles/config/wezterm/keys.lua`;
- Neovim: config cloned from `AliSajid/asimami.nvim` to `~/.config/nvim`,
  with `tree-sitter` and `lazygit`; Ctrl-h/j/k/l move across Neovim windows
  and WezTerm panes;
- mise shims activation in `~/.zprofile`;
- Git: `~/.gitconfig` and `~/.gitignore_global` (symlinks); the config's
  external commands (`nvim`, `delta`, `git-lfs`, `gh`, `hk`, `gpg`) are all
  installed by base;
- SSH: `~/.ssh/config` (copied, `0600`), holding only public hosts
  (`github.com`, `gitlab.com`, `bitbucket.org`); private hosts are included
  from the untracked `~/.ssh/config.d/`;
- GPG: `~/.gnupg/gpg-agent.conf` (rendered from a template, `0600`, in a
  `0700` directory) so gpg-agent serves as the SSH agent with a portable
  pinentry path;
- macOS user preferences (`[bootstrap.settings.macos]`): Dock, Finder,
  keyboard, trackpad, mouse, screenshot, and a few `NSGlobalDomain`
  scalars. mise ignores these on Linux, so they live in base;
- `hk` (Git hooks) and the `workstation:verify` task.

`dev`: the runtimes and CLIs listed in `config.dev.toml`, and the
`workstation:verify:dev` task.

Still to review: VS Code extensions (see `docs/migration.md`, "To review
later"). The Homebrew/application inventory has been triaged and applied
across the role layers.

## Design principles

- `asimami` is the canonical account name on every machine; configuration
  still never hard-codes a home path (use `~` / `$HOME`).
- Secrets and private credentials are never stored here; re-authenticate on
  each machine.
- Machine-wide tools and preferences belong here; project dependencies belong
  to projects (a project's own `mise.toml` overrides these global defaults).
- Generated environments, caches, and application data are recreated, not
  copied.
- The old Mac is evidence for migration, not the desired state.
- Configuration grows incrementally as real use exposes omissions.

## Repository layout

- `config.toml`: base layer (settings, bootstrap resources, tools, tasks).
- `config.<layer>.toml`: optional layers.
- `miserc.toml`: profiles (`[env_sets]`).
- `dotfiles/`: reviewed, portable dotfiles deployed by `[dotfiles]`; sources
  are relative to the repository root.
- `docs/migration.md`: migration decisions and deferred items.
- `docs/implementation-guide.md`: ordered, task-by-task plan for the
  remaining work (written for local coding agents).
- `AGENTS.md`: instructions for coding agents working on this repository.
- `scripts/preflight.sh`: diagnose (and optionally fix) a no-op `mise
  bootstrap` on a machine with a pre-existing `~/.config/mise`.
- `migration_data/`: local-only, gitignored snapshot of the old Mac. Never
  committed; contains credential-bearing files.

Because the checkout is `~/.config/mise`, mise may write machine-local files
here (`miserc.local.toml`, `config.local.toml`); they are gitignored.

## Before rebuilding the validation Mac

The Mac currently used for validation will be wiped and rebuilt with this
repository. Before wiping it:

1. Back up `migration_data/` somewhere outside Git (it is not on the remote).
2. Merge and push this repository's changes, so `--from` clones them.
