# Implementation guide for a local agent

This guide is the ordered work plan for finishing this repository. It is
written for a local coding agent (OpenCode or similar) working **one task at
a time**. `AGENTS.md` holds the rules; this file holds the plan. If the two
disagree, `AGENTS.md` wins. Stop and ask instead of guessing.

## How to use this guide

1. Read `AGENTS.md` fully before the first task in a session.
2. Pick the **first task below whose status is `todo`** and whose
   prerequisites are `done`. Do only that task.
3. Follow the task's steps in order. Each task lists:
   - **Goal**: what "done" means.
   - **Read first**: files to inspect before editing.
   - **Steps**: what to do.
   - **Decisions**: choices already made (do not reopen them) and questions
     that must go to the user.
   - **Verify**: commands that must pass, in order.
   - **Done when**: the acceptance checklist.
4. When the task is done, change its status line in this file to
   `Status: done (<short commit hash>)` in the same commit, and update
   `README.md` / `docs/migration.md` as the task says.
5. Report to the user using the "Report template" at the end, then stop.

Never batch several tasks into one change. Never skip **Verify**. If a
command in **Verify** cannot run in your environment, say so in the report;
do not claim it passed.

## Ground rules for every task

These restate the parts of `AGENTS.md` that local agents most often get
wrong.

- **Where config goes.** The repository root is mise's global config
  directory (`~/.config/mise` links to it after bootstrap).
  - Base layer, every machine: `config.toml`.
  - Optional layers: `config.<layer>.toml` (today `dev`, `gui`,
    `datasci`, `cloud`, `gaming`, `media`).
  - Profiles: `miserc.toml` `[env_sets]` (today `personal-mac = ["dev"]`).
  - Dotfile sources: `dotfiles/...`, mapped in `[dotfiles]` of the layer
    that owns them. Paths in `source` are relative to the repository root.
  - Never create a root `mise.toml`.
- **Declare once.** Before adding a package, tool, dotfile, or setting,
  search every `config*.toml`:

  ```sh
  grep -n '<name>' config*.toml miserc.toml
  ```

- **Packages vs tools.** Versioned developer tools and runtimes go in
  `[tools]` (mise). Host packages, GUI apps (`brew-cask:`), and things mise
  cannot install go in `[bootstrap.packages]`. Not both.
- **No invented keys.** Before using a mise key you have not seen in this
  repository, prove it parses (see "Testing a new mise key").
- **No secrets, no machine paths.** Never write tokens, keys, hostnames that
  look private, `/Users/...`, `/opt/homebrew`, or `aimami` into tracked
  files. Never print the contents of credential files.
- **No applying.** Do not run `mise bootstrap` without `--dry-run`, and do
  not run `--force-dotfiles`, `--prune-dotfiles`, `packages prune`,
  `unapply`, `defaults write`, or `launchctl` unless the user explicitly
  asks in this session.
- **`migration_data/` is read-only evidence.** Never edit, move, commit, or
  delete it. If it is missing, say so and continue from the repository alone.
- **Commits.** Work on a feature branch, never `main`. One task = one
  commit (or a few small ones). Conventional commit messages
  (`feat:`, `fix:`, `docs:`, `build:`). Only push when the user asks.

## Standard commands

The machine you run on may not have `~/.config/mise` linked to this checkout
yet. These forms evaluate the repository as the global config **without
touching the machine**. Run them from `/tmp`:

```sh
REPO=~/workstation-bootstrap   # adjust if the checkout lives elsewhere
cd /tmp

# Which files load, per profile
MISE_CONFIG_DIR=$REPO mise config ls
MISE_CONFIG_DIR=$REPO mise -E personal-mac config ls

# Resource plan and full dry run
MISE_CONFIG_DIR=$REPO mise -E personal-mac bootstrap plan
MISE_CONFIG_DIR=$REPO mise -E personal-mac bootstrap --dry-run

# Read-only verification tasks
MISE_CONFIG_DIR=$REPO mise -E personal-mac run workstation:verify
MISE_CONFIG_DIR=$REPO mise -E personal-mac run workstation:verify:dev
```

If `readlink ~/.config/mise` already prints the checkout path, plain
`mise ...` from any directory is equivalent.

Repository hygiene, from the checkout:

```sh
git status --short
git diff --check
zsh -n dotfiles/zshrc && zsh -n dotfiles/zshenv
```

Known, expected dry-run noise on the validation Mac: bootstrap refuses to
overwrite pre-existing regular files (`~/.config/starship.toml`,
`~/.config/wezterm/*.lua`). That is not a failure of your change, but any
**new** path in that list is, and must be explained in the report.

### Testing a new mise key

```sh
d=$(mktemp -d) && cd "$d"
cat > mise.toml <<'EOF'
# paste the smallest snippet that uses the new key
EOF
mise trust -q mise.toml
mise bootstrap plan        # an "unknown field" warning means: do not use it
cd / && rm -rf "$d"
```

Also check `mise <command> --help` and https://mise.jdx.dev. If the key is
unsupported in the installed mise version, document the gap instead of
using it.

### Testing a dotfile mapping end to end (optional, safe)

Use a throwaway home so nothing real is changed:

```sh
S=$(mktemp -d); mkdir -p "$S/home/.config"
ln -s ~/workstation-bootstrap "$S/home/.config/mise"
cd "$S/home" && env HOME="$S/home" XDG_CONFIG_HOME="$S/home/.config" \
  MISE_DATA_DIR="$S/data" MISE_STATE_DIR="$S/state" MISE_CACHE_DIR="$S/cache" \
  mise -E personal-mac bootstrap --only dotfiles --yes
ls -la "$S/home" "$S/home/.config"   # inspect the links
cd / && rm -rf "$S"
```

## Current state (start here)

Already done (see `docs/migration.md` for details): composable layer model;
zsh with zinit and starship; WezTerm; Neovim (separate `asimami.nvim` repo
cloned to `~/.config/nvim`); global mise config split into base `[settings]`
and the `dev` layer.

Branch `feat/add-more-configuration` holds this work. `main` is behind.

---

## Phase 0: Land the pending work

### Task 0.1: Commit and merge the global-config migration

Status: todo

- **Goal:** `main` contains the layered global-config layout, and the
  remote is up to date.
- **Read first:** `git status`, `git log --oneline main..HEAD`.
- **Steps:**
  1. Run all **Verify** commands below on the branch.
  2. Commit any uncommitted changes from the global-config migration
     (`config.toml`, `config.dev.toml`, `miserc.toml`, `.gitignore`, docs)
     with message `feat: make the repository the global mise config with a dev layer`.
  3. Ask the user before merging into `main` and before pushing.
- **Verify:** `git diff --check`; the standard dry run; `workstation:verify:dev`.
- **Done when:** the user has approved, `main` includes the branch, and
  `git status` is clean.

---

## Phase 1: Finish the base layer

### Task 1.1: Deploy the Git configuration

Status: done (dee8b3f)

- **Goal:** `~/.gitconfig` and the global ignore file come from this repo.
- **Read first:** `dotfiles/gitconfig`, `dotfiles/gitignore_global`,
  `docs/migration.md` ("Deferred"), `migration_data/gitconfig` (compare only).
- **Steps:**
  1. Check every external command `dotfiles/gitconfig` references (pager,
     diff/merge tools, filters, hooks, signing program). Each must be
     installed by base (`config.toml`) or wrapped so a missing tool is
     harmless. `meld` is a GUI app: either add `brew-cask:meld` to base or
     remove/guard its use. Ask the user which.
  2. Check that `core.excludesfile` (or equivalent) points to a portable
     path such as `~/.config/git/ignore`, not a home-specific path.
  3. Check the signing setup: the key **ID** may be tracked; key material
     may not. Confirm `gpg.program` is a command name, not an absolute path.
  4. Add to `[dotfiles]` in `config.toml`:
     `"~/.gitconfig" = { source = "dotfiles/gitconfig", mode = "symlink" }`
     and the ignore file at the path the config references (prefer
     `~/.config/git/ignore`; move/rename the source to
     `dotfiles/config/git/ignore` if you change it).
  5. Remove the "Deferred" note for Git in `docs/migration.md`; record the
     decision. Update `README.md` "What is managed today".
- **Decisions:** User-identifying values that are already in the tracked
  gitconfig (name, email, signing key ID) stay as they are. Do not add new
  personal data.
- **Verify:** `git config --file dotfiles/gitconfig --list >/dev/null`
  (parses); the standard dry run (new targets should appear as conflicts on
  the validation Mac, since regular files exist there; list them); the
  end-to-end dotfile test.
- **Done when:** both files are mapped, every referenced tool is installed
  or guarded, docs updated.

### Task 1.2: Add Git and GPG checks to verification

Status: done (fe07a9a)

- **Goal:** `workstation:verify` also proves Git config deployment.
- **Steps:** extend the `workstation:verify` script in `config.toml` with
  `test -L ~/.gitconfig`, `git config --global --get user.name >/dev/null`,
  and a check that the ignore file exists. Keep the script's `set -eu`
  style and its "missing ..." messages.
- **Verify:** run the task (expect failures only for things not yet applied
  on this machine; list them).
- **Done when:** the task checks Git deployment and stays read-only.

### Task 1.3: SSH client configuration (public part only)

Status: done (c21efe3)

- **Goal:** a safe, portable `~/.ssh/config` managed by the repo, or a
  documented decision not to manage it.
- **Read first:** `AGENTS.md` security rules (SSH section);
  `migration_data/ssh-config` (**do not print it into chat or logs;
  summarize only structure**); the `gpg-agent`/SSH comment in
  `dotfiles/zshrc`.
- **Steps:**
  1. Classify each `Host`/`Match` block: personal hosts, work/institutional
     hosts, defunct hosts. Ask the user which hosts are still in use; do not
     guess.
  2. Reject any block with `ForwardAgent yes` on a wildcard,
     `StrictHostKeyChecking no`, `UserKnownHostsFile /dev/null`, or absolute
     home paths. Report them to the user as findings; do not migrate them.
  3. `IdentityFile` lines may reference key **paths** under `~/.ssh/`, never
     key contents. The agent is gpg-agent (YubiKey), so most hosts need no
     `IdentityFile` at all.
  4. If anything remains, create `dotfiles/ssh/config` and map it with
     `mode = "copy"` and `permissions = "0600"` if mise supports it (test
     the keys first); SSH refuses group/world-writable configs, and a
     symlink into the repo may be rejected. If copy mode is unsupported,
     document the gap and stop.
  5. Private hostnames: if a hostname should not be public, keep that block
     out of Git and document a `~/.ssh/config.d/` local include instead
     (`Include config.d/*` at the top of the managed file).
- **Decisions:** never weaken SSH security; never commit keys,
  `known_hosts`, or agent sockets (`.gitignore` already blocks most).
- **Verify:** `ssh -G -F dotfiles/ssh/config <alias> >/dev/null` for each
  alias (parses); `git diff` contains no private hostnames the user did not
  approve; dry run.
- **Done when:** the user has approved the host list and the file is
  managed, or the decision not to manage SSH is recorded.

### Task 1.4: GPG agent configuration

Status: done (3c8e428)

- **Goal:** `gpg-agent` works as the SSH agent on a fresh machine.
- **Read first:** `dotfiles/zshrc` (GPG section). Look for
  `gpg-agent.conf` / `gpg.conf` evidence in `migration_data/` (search;
  configs only, never keyrings).
- **Steps:**
  1. Create `dotfiles/gnupg/gpg-agent.conf` with `enable-ssh-support` and a
     `pinentry-program` that is portable. A pinentry path is
     machine-specific: prefer installing `brew:pinentry-mac` and ask the user
     how to reference it without hard-coding a prefix (options: a mise
     template using `brew --prefix`, or a wrapper script in `~/.local/bin`).
  2. Map it to `~/.gnupg/gpg-agent.conf` with `mode = "copy"` (gpg is
     strict about `~/.gnupg` permissions; the directory must be `0700`).
  3. Never touch `~/.gnupg` keyrings, `trustdb.gpg`, or `private-keys-v1.d`.
- **Verify:** `gpgconf --check-programs` (where available); dry run;
  end-to-end dotfile test showing file permissions.
- **Done when:** config is managed, permissions are correct, docs updated.

### Task 1.5: Manage the Homebrew shell environment

Status: done (d5635e4)

- **Goal:** `~/.zprofile`'s Homebrew `shellenv` line is no longer
  unmanaged (see `docs/migration.md`).
- **Steps:**
  1. Decide where Homebrew's environment is set. Preferred: in
     `dotfiles/zshenv` or `.zprofile` via a guarded loop over the standard
     install locations, so no prefix is hard-coded in a single assumption:
     run `brew shellenv` from whichever `brew` exists. Ask the user if
     unsure; `AGENTS.md` forbids hard-coding one prefix.
  2. Do not let mise edit `.zshrc`; `[bootstrap.mise_shell_activate]`
     manages only the shims block in `~/.zprofile`. Do not break it.
- **Verify:** `zsh -n` on changed files; open a login shell with
  `env -i HOME=$HOME TERM=$TERM zsh -lic 'command -v brew git'` (read-only).
- **Done when:** a fresh login shell finds `brew`, docs updated.

---

## Phase 2: Applications and packages

### Task 2.1: Triage the Homebrew inventory

Status: done (1d7cd55)

- **Goal:** a reviewed decision table, not a package dump.
- **Read first:** `migration_data/Brewfile.old` (~290 formulae, 37 casks,
  12 taps, 9 VS Code extensions), `migration_data/applications.txt`,
  `migration_data/mise-tools.txt`, all `config*.toml`.
- **Steps:**
  1. Create `docs/inventory/homebrew.md` with one table:
     `name | kind (formula/cask/tap) | decision | layer | reason`.
     Decisions: `base`, `layer:<name>`, `already-managed`, `mise-tool`,
     `dependency-only`, `obsolete`, `ask`.
  2. Mark formulae that are only dependencies of others as
     `dependency-only` (use `brew uses --installed` or the Brewfile's
     comments where present; if unsure, `ask`).
  3. Anything already declared in `config*.toml`, or provided by mise
     `[tools]`, is `already-managed`/`mise-tool`. Never declare it twice.
  4. Do not edit any `config*.toml` in this task.
  5. Present the `ask` rows to the user as one grouped question.
- **Done when:** every Brewfile line has a row, and the user has answered
  the `ask` rows.

### Task 2.2: Apply the triage, one layer per task

Status: done (base e3cfeb9, dev b5b339b, gui 2457fd5, datasci b51d44f, cloud cd1ef39, gaming b45ad24, media e8e63ea)

Repeat this task once per target layer (base first, then each role layer).

- **Goal:** packages decided for one layer are declared there.
- **Steps:**
  1. For a new layer, create `config.<layer>.toml` with a header comment
     (purpose; "select with `-E <layer>`"), add it to a profile in
     `miserc.toml` only if the user wants it on that profile, and add a
     `workstation:verify:<layer>` task that checks a few key commands.
  2. Add packages as `"brew:<name>" = "latest"` or
     `"brew-cask:<name>" = "latest"`. Comment only non-obvious entries.
  3. Taps: declare only taps that a kept package needs (see
     `mise bootstrap packages brew --help` for the tap syntax).
  4. Update the triage table's status column and `README.md` (layer and
     profile tables).
- **Verify:** `MISE_CONFIG_DIR=$REPO mise -E <layer> bootstrap plan` lists the
  new packages as `create`; the standard dry run; `config ls` per profile.
- **Done when:** the layer bootstraps cleanly alone on top of base.

Suggested layers from earlier decisions: `datasci` (R, RStudio, Quarto,
`arf`/`radian` for R.nvim; consider moving Quarto from `dev`), `cloud`
(k8s, k9s, cloud CLIs), `gaming`/`media` (GUI apps only, never saves or
profiles).

### Task 2.3: Homebrew services

Status: done (26f830b)

- **Goal:** decide which of the old services (`podman`, `tor`,
  `transmission-cli`, `unbound`, `zellij`) should run.
- **Steps:** all were `none` (not running) on the old Mac. Default decision:
  manage none. Ask the user only if one is wanted; then use
  `[bootstrap.services]` (check its syntax first) in the owning layer.
- **Done when:** the decision is recorded in `docs/migration.md`.

---

## Phase 3: Remaining user-owned configuration

Do one application per task, in this order (most-used first). For each:

1. Inspect `migration_data/config/<app>/` file by file. Classify each file
   (`AGENTS.md` "Classify source material").
2. Copy only intentional, portable config to `dotfiles/config/<app>/...`,
   preserving the destination path (`dotfiles/config/jj/config.toml` ->
   `~/.config/jj/config.toml`). Use per-file `[dotfiles]` entries.
3. Remove absolute paths, usernames, tokens, and machine assumptions.
4. Put the mapping in the layer that installs the app.
5. Add a short entry to `docs/migration.md` ("Source", "Kept", "Dropped and
   why").

| Task | App | Notes |
| --- | --- | --- |
| 3.1 | `jj` | Preserve the working jj workflow (`AGENTS.md`). Also decide whether `jj` itself is base or `dev`. Starship has commented-out jj modules; leave them. |
| 3.2 | `gh` | `config.yml` only. **Never** `hosts.yml` (credentials). |
| 3.3 | `lazygit` | Base (lazygit is installed by base). |
| 3.4 | `bat` | Base. Check for a theme that matches Catppuccin. |
| 3.5 | `k9s` | `cloud` layer. Skip `clusters/`, screen dumps, and anything with contexts or tokens. |
| 3.6 | `karabiner` | macOS-only; base or a `macos` platform file. Large JSON; keep only rules the user confirms. |
| 3.7 | `topgrade` | Check whether it conflicts with `mise bootstrap --upgrade`; ask the user before keeping it. |
| 3.8 | `tmux`, `zellij` | Ask whether either is still used now that WezTerm has panes and workspaces. Default: do not migrate. |
| 3.9 | `nushell`, `clojure`, `mpv`, `vale`, `rstudio`, `R` | One task each, only if the user confirms use. `rstudio`/`R` go in `datasci`. `clojure` is resolved: removed from `dev` (its only mise backend, vfox, is disabled by base), see `docs/migration.md` "clojure". |

Do **not** migrate (generated, credential, or app-managed state): `gcloud`,
`firebase`, `auth0`, `sanity`, `containers`, `configstore`, `.wrangler`,
`github-copilot`, `fossil.db`, `simple-update-notifier`, `yarn`, `jgit`,
`QtProject`, `menus`, `StardewValley`, `Stardrop`, `mudlet`, `coc`,
`home-manager`, `nix-darwin`, `starship.toml.bak`, `nvim-nvchad`. Record any
exception the user asks for in `docs/migration.md`.

---

## Phase 4: macOS behavior

### Task 4.1: macOS defaults, one group at a time

Status: done (prerequisite: 0.1). All eight groups the user selected are
managed in base (`config.toml`): Dock, Finder, keyboard/key repeat, trackpad,
mouse, screenshots, and general (NSGlobalDomain). The login-window group held
no durable intent, so nothing was declared. See `docs/migration.md`
"macOS preferences".

- **Goal:** intentional macOS preferences are declarative.
- **Read first:** `mise bootstrap macos --help`; the `[bootstrap.settings.macos]`
  docs; `migration_data/mac-defaults.txt` (~88k lines; **search, do not read
  it all**).
- **Steps:**
  1. Ask the user which preference groups matter (for example Dock,
     Finder, keyboard repeat, trackpad, screenshots). Do one group per task.
  2. For the chosen group, find the keys in `mac-defaults.txt` with `grep`
     on the domain (`com.apple.dock`, `com.apple.finder`, `NSGlobalDomain`).
     Keep only values the user deliberately set (not defaults, not
     timestamps, not window positions, not recent-items lists).
  3. Declare them in base (or a `macos` platform file), with a comment per
     key explaining the effect.
- **Decisions:** never replay the dump wholesale. Never use `defaults
  write` directly in this repo.
- **Verify:** test the key syntax in a scratch dir; dry run shows only the
  intended keys.
- **Done when:** one group is managed and documented.

### Task 4.2: LaunchAgents

Status: done (prerequisite: 4.1)

Decision: no user LaunchAgent is durable intent, so nothing is declared via
`[bootstrap.macos.launchd]`. All 13 in `migration_data/launch-agents.txt` are
app-managed (MathWorks, SteamClean, GPG agent ×2, Keybase ×3, git maintenance
×3) or Homebrew services (emacs-plus@28/@31, postgresql@14 — Task 2.3 "manage
none"). See `docs/migration.md` "LaunchAgents".

- **Goal:** recreate only user LaunchAgents that the user wants.
- **Read first:** `migration_data/launch-agents.txt` (user agents),
  `global_launch_agents.txt` and `global_launch_daemons.txt` (system and
  vendor: almost always **not** ours).
- **Steps:** list each user agent with its likely owner (an app's updater,
  Homebrew service, or a personal job). App updaters are recreated by the
  app; Homebrew services belong to Task 2.3. Ask the user about personal
  jobs; manage approved ones with `[bootstrap.macos.launchd]` (check syntax).
- **Done when:** each agent has a recorded decision.

---

## Phase 5: Validation rebuild (with the user)

### Task 5.1: Pre-wipe checklist

Status: prepared (checklist recorded in `docs/migration.md`, "Pre-wipe
checklist (Task 5.1)"; not ready to wipe — items 1 and 3 are blocked on the
user, the rest pass)

The user performs or approves each item; the agent prepares and checks.

1. `migration_data/` is backed up outside Git (ask the user to confirm;
   do not do it yourself).
2. `asimami.nvim`: local changes committed and pushed; `ref` in
   `config.toml` points to the intended branch.
3. This repository: `main` contains everything; pushed.
4. Standard dry run and both verify tasks pass, apart from the documented
   pre-existing file conflicts.
5. The README bootstrap steps match `config.toml` and `miserc.toml`.

### Task 5.2: Rebuild and record findings

Status: todo (prerequisite: 5.1; the user wipes the Mac)

1. The user follows `README.md` "Bootstrap a fresh Mac" as account
   `asimami`, using profile `personal-mac`.
2. After bootstrap, run `mise bootstrap status`,
   `mise run workstation:verify`, `mise run workstation:verify:dev`, open a
   new WezTerm window, and start `nvim` once (plugins and Mason tools
   install on first start).
3. Record every failure or manual step in `docs/migration.md` under
   "Rebuild findings", then fix each one as its own task.
4. Done when a second `mise bootstrap` run reports nothing to change.

---

## Phase 6: Later (do not start without the user)

- Linux layers (`config.linux.toml` or `auto_env`), with apt/dnf name
  mappings for base packages.
- Replacing `"latest"` with pins or a lockfile if reproducibility needs it.
- Moving the Neovim `ref` to `personal` after the branch is merged there.

---

## Report template

End every task with this report:

```text
Task: <id and title>
Branch / commit: <branch> / <hash or "not committed">

Changed:
- <file>: <what and why>

Layer(s): <base | dev | ...>
Decisions made: <choices, with the reason>
Questions for the user: <or "none">

Verified:
- <command>: <passed | failed: summary | not run: why>

Remaining / risks:
- <anything not done, or that could not be verified>
```
