# workstation-bootstrap

Declarative, reproducible configuration for my machines, applied with
[mise](https://mise.jdx.dev) bootstrap.

This repository describes the machines I intend to have, not an archive of a
particular Mac. A fresh machine should reach its intended state from a clean
OS install, mise, and this repository alone.

The design is composable: a small shared **base** plus opt-in **layers** that
each machine selects. Today the repository covers a macOS personal
workstation; role layers and Linux support are planned (see
[Layers](#layers-planned)).

## Bootstrap a fresh Mac

1. Install the Xcode Command Line Tools (C compiler and `make`, needed for
   Neovim's treesitter parsers and source builds), then mise (2026.9.12 or
   newer, see `min_version` in `mise.toml`):

   ```sh
   xcode-select --install
   curl https://mise.run | sh
   ~/.local/bin/mise --version
   ```

2. Clone this repository and apply it. `--from` clones the repository (and
   offers to install `git` with the host package manager if it is missing),
   then bootstraps from it:

   ```sh
   ~/.local/bin/mise bootstrap --from https://github.com/AliSajid/workstation-bootstrap.git \
     --from-dir ~/workstation-bootstrap --dry-run
   ~/.local/bin/mise bootstrap --from https://github.com/AliSajid/workstation-bootstrap.git \
     --from-dir ~/workstation-bootstrap
   ```

   If you already cloned it, the equivalent from inside the checkout is:

   ```sh
   cd ~/workstation-bootstrap
   mise trust
   mise bootstrap --dry-run
   mise bootstrap
   ```

3. Open a new terminal, then check the result:

   ```sh
   cd ~/workstation-bootstrap
   mise bootstrap status
   mise run verify
   ```

4. Re-authenticate tools manually; no credentials are stored here (for
   example `gh auth login`, GPG/SSH keys from their own secure source).

For an unattended run, add `--yes`. Bootstrap is safe to repeat: parts that
already match are left alone. To pick up repository changes later, run
`git pull` and then `mise bootstrap` from the checkout.

### Current limitation: project mode

All configuration currently lives in the root `mise.toml`, which mise loads
only when it runs **inside the checkout**. Bootstrap resources (packages,
dotfiles, repos, shell activation) apply machine-wide, but `[tools]` entries
are only active inside this directory.

Global language runtimes (go, java, python, node, rust, uv, …) are **not yet
managed** by this repository; they live in an unmanaged
`~/.config/mise/config.toml`. Until the migration below is done, a freshly
bootstrapped machine will not have them.

## Layers (planned)

The target architecture makes this repository mise's **global**
configuration: a directory in the checkout is linked to `~/.config/mise`
(`mise bootstrap --config-dir`), so the base and the selected layers apply
everywhere. Each layer is a mise config environment:

| Layer | File | Contents |
| --- | --- | --- |
| base | `config.toml` | Shell, Git, core CLI tools, mise activation, verification. Always loaded. |
| `dev` | `config.dev.toml` | Global default language runtimes and developer CLIs. |
| `datasci` | `config.datasci.toml` | R, Quarto, and related tools. |
| `cloud` | `config.cloud.toml` | Kubernetes and cloud CLIs. |
| `gaming` / `media` | `config.<name>.toml` | GUI applications (not their data). |

Named machine profiles (for example `personal-mac`) are `[env_sets]` in a
tracked `miserc.toml`. Each machine records its selection in an untracked
`miserc.local.toml`, written by `--save-env`. The intended flow is:

```sh
mise -E personal-mac bootstrap --from https://github.com/AliSajid/workstation-bootstrap.git \
  --from-dir ~/workstation-bootstrap --config-dir <config-dir> --save-env
```

**None of this exists yet.** Layers are created when a task needs them; this
table is the plan, not current behavior. Linux layers come later. See
`AGENTS.md` for the layer rules.

## What is managed today

- a small CLI package baseline via Homebrew (`[bootstrap.packages]`);
- Zsh: `~/.zshrc` and `~/.zshenv` (zinit plugins), with zinit cloned to
  `~/.local/share/zinit/zinit.git`;
- the starship prompt and `~/.config/starship.toml`, plus FiraCode Nerd Font
  for its glyphs;
- WezTerm and `~/.config/wezterm/` (`wezterm.lua`, `keys.lua`), already set to
  FiraCode Nerd Font and Catppuccin Frappé to match Neovim. Leader is
  Ctrl-Space; see the header of `dotfiles/config/wezterm/keys.lua`;
- Neovim: config cloned from `AliSajid/asimami.nvim` to `~/.config/nvim`,
  with `tree-sitter-cli` and `lazygit`; Ctrl-h/j/k/l move across Neovim
  windows and WezTerm panes;
- mise shims activation in `~/.zprofile`;
- `hk` (active inside the checkout only, see above);
- a `verify` task.

Reviewed but **not yet deployed**: `dotfiles/gitconfig` and
`dotfiles/gitignore_global` (see `docs/migration.md`, "Deferred").

Still to review: global mise runtimes, SSH, GPG, macOS
preferences, LaunchAgents, and the
larger Homebrew/application inventory.

## Design principles

- `asimami` is the canonical account name on every machine; configuration
  still never hard-codes a home path (use `~` / `$HOME`).
- Secrets and private credentials are never stored here; re-authenticate on
  each machine.
- Machine-wide tools and preferences belong here; project dependencies belong
  to projects.
- Generated environments, caches, and application data are recreated, not
  copied.
- The old Mac is evidence for migration, not the desired state.
- Configuration grows incrementally as real use exposes omissions.

## Repository layout

- `mise.toml`: desired state (bootstrap resources, tools, tasks).
- `dotfiles/`: reviewed, portable dotfiles deployed by `[dotfiles]`.
- `docs/migration.md`: migration decisions and deferred items.
- `AGENTS.md`: instructions for coding agents working on this repository.
- `migration_data/`: local-only, gitignored snapshot of the old Mac. Never
  committed; contains credential-bearing files.

## Before rebuilding the validation Mac

The Mac currently used for validation will be wiped and rebuilt with this
repository. Before wiping it:

1. Back up `migration_data/` somewhere outside Git (it is not on the remote).
2. Bring the global mise runtimes into the repository (the global-config
   migration above), or they will be lost.
3. Commit and push all repository changes.
