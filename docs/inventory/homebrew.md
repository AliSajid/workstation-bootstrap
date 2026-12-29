# Homebrew inventory triage

Task 2.1. Decision table for every line of `migration_data/Brewfile.old`
(687 lines: 12 taps, ~290 formulae, 37 casks, 9 VS Code extensions, 17
go/cargo/npm entries). This is a **decision record only** — no `config*.toml`
is edited in this task. The 28 `ask` rows were presented to the user as one
grouped question and are now resolved; their final dispositions are recorded
in the tables above and summarized in "Resolved ask rows" below.

## Applied layers

Task 2.2 applies this triage, one layer per task. Status of each target layer:

| layer | file | status |
| --- | --- | --- |
| base | `config.toml` | applied: GNU coreutils/findutils/gawk/gnu-sed/gnu-tar/grep/make/wget/tree, gcc, bash, YubiKey tooling (age-plugin-yubikey, ykman, ykpers), bitwarden-cli. `zsh-completions`/`zsh-syntax-highlighting` are zinit snippets in `dotfiles/zshrc`, not Homebrew packages. |
| dev | `config.dev.toml` | applied: mise tools (opencode, graphite, pandoc, scorecard, gitleaks, cocogitto, cfssl, mkcert), Homebrew packages (llvm, flock, nmap, tor, bacon), casks (claude-code@latest, meld, sublime-text, synalyze-it-pro, jetbrains-toolbox). `anomalyco/tap`/`withgraphite/tap` don't exist; opencode/graphite are in core and as mise tools. |
| gui | `config.gui.toml` | applied: casks appcleaner, betterzip, firefox. |
| datasci | `config.datasci.toml` | applied: brew jannis-baum/tap/vivify, apache-arrow-glib; casks netlogo, quarto, ollama-app. |
| cloud | `config.cloud.toml` | applied: mise tools granted, trivy; brew auth0/auth0-cli/auth0; casks gcloud-cli, multipass, session-manager-plugin. |
| gaming | `config.gaming.toml` | applied: brew freeciv, sdl2-compat, libslirp; casks dosbox, gog-galaxy, renpy, spatterlight. |
| media | `config.media.toml` | applied: mise tools exiftool, yt-dlp; brew qpdf, transmission-cli; cask transmission. |

## Decision vocabulary

| decision | meaning |
| --- | --- |
| `base` | belongs in `config.toml` (every machine). |
| `layer:<name>` | belongs in `config.<name>.toml` (opt-in role layer). |
| `already-managed` | already declared in a current `config*.toml`; no action. |
| `mise-tool` | managed by mise `[tools]`/`aqua`/`pipx`, not Homebrew. |
| `dependency-only` | pulled in transitively; not a direct install. |
| `obsolete` | superseded, retired, or a toy; drop. |
| `ask` | personal/ambiguous; needs user decision (grouped question below). |

## Taps

| name | kind | decision | layer | reason |
| --- | --- | --- | --- | --- |
| `homebrew/core` | tap | obsolete | — | default tap, redundant. |
| `homebrew/cask` | tap | obsolete | — | default tap, redundant. |
| `homebrew/services` | tap | obsolete | — | default tap, redundant. |
| `homebrew/bundle` | tap | obsolete | — | default tap, redundant. |
| `bysiber/cleardisk` | tap | obsolete | — | no usable formula. |
| `d12frosted/emacs-plus` | tap | obsolete | — | Emacs+ build; dropped (emulators/virtualization bucket). |
| `libsql/sqld` | tap | obsolete | — | libSQL server; dropped (emulators/virtualization bucket). |
| `riscv-software-src/riscv` | tap | obsolete | — | RISC-V toolchain; dropped (emulators/virtualization bucket). |
| `slp/krunkit` | tap | obsolete | — | Krunkit emulator; dropped (emulators/virtualization bucket). |
| `tursodatabase/tap` | tap | obsolete | — | Turso/SQLite server; dropped (emulators/virtualization bucket). |
| `anomalyco/tap` | tap | mise-tool | dev | tap does not exist; `opencode` is in core and as a mise tool. |
| `withgraphite/tap` | tap | mise-tool | dev | tap does not exist; `graphite` is in core and as a mise tool. |
| `jannis-baum/tap` | tap | layer:datasci | datasci | data-science tooling. |
| `auth0/auth0-cli` | tap | layer:cloud | cloud | Auth0 CLI. |
| `common-fate/granted` | tap | mise-tool | cloud | AWS credential tooling; in mise. |

## Formulae

| name | kind | decision | layer | reason |
| --- | --- | --- | --- | --- |
| `git` | formula | already-managed | base | in `config.toml`. |
| `gh` | formula | already-managed | base | in `config.toml`. |
| `neovim` | formula | already-managed | base | in `config.toml`. |
| `lazygit` | formula | already-managed | base | in `config.toml`. |
| `ripgrep` | formula | already-managed | base | in `config.toml`. |
| `fd` | formula | already-managed | base | in `config.toml`. |
| `jq` | formula | already-managed | base | in `config.toml`. |
| `git-delta` | formula | already-managed | base | in `config.toml`. |
| `git-lfs` | formula | already-managed | base | in `config.toml`. |
| `gnupg` | formula | already-managed | base | in `config.toml`. |
| `pinentry-mac` | formula | already-managed | base | in `config.toml`. |
| `fzf` | formula | already-managed | base | in `config.toml`. |
| `just` | formula | already-managed | base | in `config.toml`. |
| `bat` | formula | already-managed | base | in `config.toml`. |
| `eza` | formula | already-managed | base | in `config.toml`. |
| `starship` | formula | already-managed | base | in `config.toml`. |
| `coreutils` | formula | base | base | GNU coreutils for macOS. |
| `findutils` | formula | base | base | GNU find for macOS. |
| `gawk` | formula | base | base | GNU awk for macOS. |
| `gnu-sed` | formula | base | base | GNU sed for macOS. |
| `gnu-tar` | formula | base | base | GNU tar for macOS. |
| `grep` | formula | base | base | GNU grep for macOS. |
| `make` | formula | base | base | GNU make for macOS. |
| `wget` | formula | base | base | download tool. |
| `tree` | formula | base | base | general directory listing. |
| `gcc` | formula | base | base | C compiler, core dev. |
| `bash` | formula | base | base | shell. |
| `age-plugin-yubikey` | formula | base | base | YubiKey support, core security. |
| `ykman` | formula | base | base | YubiKey management. |
| `ykpers` | formula | base | base | YubiKey personalization. |
| `zsh-completions` | formula | base | base | zinit snippet in `dotfiles/zshrc`. |
| `zsh-syntax-highlighting` | formula | base | base | zinit snippet in `dotfiles/zshrc`. |
| `shellcheck` | formula | mise-tool | dev | in `mise-tools.txt`. |
| `openjdk` | formula | mise-tool | dev | java in mise provides JDK. |
| `hugo` | formula | mise-tool | dev | hugo-extended in mise. |
| `opentofu` | formula | mise-tool | cloud | in mise. |
| `markdownlint-cli` | formula | mise-tool | dev | markdownlint-cli2 in mise. |
| `virtualenv` | formula | mise-tool | dev | superseded by uv/python venv. |
| `node` | formula | already-managed | dev | in `config.dev.toml`. |
| `perl` | formula | already-managed | dev | in `config.dev.toml`. |
| `python@3.13` | formula | already-managed | dev | in `config.dev.toml`. |
| `cosign` | formula | already-managed | dev | in `config.dev.toml`. |
| `syft` | formula | already-managed | dev | in `config.dev.toml`. |
| `pre-commit` | formula | already-managed | dev | pipx:pre-commit in `config.dev.toml`. |
| `zizmor` | formula | already-managed | dev | in `config.dev.toml`. |
| `python@3.10` | formula | obsolete | — | old version; dev has 3.13/3.14. |
| `python@3.9` | formula | obsolete | — | old version; dev has 3.13/3.14. |
| `ruby-build` | formula | obsolete | — | superseded by mise. |
| `rustup` | formula | obsolete | — | superseded by mise. |
| `mise` | formula | obsolete | — | installed via mise installer, not brew. |
| `nvm` | formula | obsolete | — | superseded by mise. |
| `yadm` | formula | obsolete | — | superseded by mise. |
| `zsh` | formula | obsolete | — | system shell. |
| `hub` | formula | obsolete | — | superseded by gh. |
| `gitui` | formula | obsolete | — | superseded by lazygit. |
| `the_silver_searcher` | formula | obsolete | — | superseded by ripgrep. |
| `ack` | formula | obsolete | — | superseded by ripgrep. |
| `spaceship` | formula | obsolete | — | superseded by starship. |
| `powerline-go` | formula | obsolete | — | superseded by starship. |
| `keybase` | formula | obsolete | — | service shut down. |
| `cmatrix` | formula | obsolete | — | toy. |
| `cowsay` | formula | obsolete | — | toy. |
| `fortune` | formula | obsolete | — | toy. |
| `agg` | formula | obsolete | — | niche one-off asciicast converter. |
| `llvm` | formula | layer:dev | dev | standalone dev tool; no mise tool. |
| `flock` | formula | layer:dev | dev | standalone utility; no mise tool. |
| `nmap` | formula | layer:dev | dev | network scanning; no mise tool. |
| `tor` | formula | layer:dev | dev | anonymizing proxy; no mise tool. |
| `pandoc` | formula | mise-tool | dev | document conversion; in mise. |
| `scorecard` | formula | mise-tool | dev | supply-chain scoring; in mise. |
| `gitleaks` | formula | mise-tool | dev | secret scanning; in mise. |
| `cocogitto` | formula | mise-tool | dev | git wrapper (`cog`); in mise. |
| `bacon` | formula | layer:dev | dev | cargo test runner; no mise tool. |
| `cfssl` | formula | mise-tool | dev | cert signing; in mise. |
| `mkcert` | formula | mise-tool | dev | local certs; in mise. |
| `claude-code@latest` | cask | layer:dev | dev | coding agent; cask. |
| `meld` | cask | layer:dev | dev | diff/merge GUI. |
| `sublime-text` | cask | layer:dev | dev | editor. |
| `synalyze-it-pro` | cask | layer:dev | dev | IDE. |
| `jetbrains-toolbox` | cask | layer:dev | dev | IDE manager. |
| `gcloud-cli` | cask | layer:cloud | cloud | GCP CLI. |
| `multipass` | cask | layer:cloud | cloud | VM management. |
| `session-manager-plugin` | cask | layer:cloud | cloud | AWS session manager. |
| `trivy` | formula | mise-tool | cloud | container scanning; in mise. |
| `netlogo` | cask | layer:datasci | datasci | simulation. |
| `quarto` | cask | layer:datasci | datasci | document engine. |
| `ollama-app` | cask | layer:datasci | datasci | local LLM runtime. |
| `apache-arrow-glib` | formula | layer:datasci | datasci | Arrow C library. |
| `vivify` | formula | layer:datasci | datasci | from jannis-baum/tap; data-science tooling. |
| `exiftool` | formula | mise-tool | media | metadata; in mise. |
| `qpdf` | formula | layer:media | media | PDF manipulation. |
| `transmission-cli` | formula | layer:media | media | torrent client. |
| `yt-dlp` | formula | mise-tool | media | media downloader; in mise. |
| `freeciv` | formula | layer:gaming | gaming | game. |
| `dosbox` | cask | layer:gaming | gaming | emulator. |
| `gog-galaxy` | cask | layer:gaming | gaming | game launcher. |
| `renpy` | cask | layer:gaming | gaming | visual-novel engine. |
| `spatterlight` | cask | layer:gaming | gaming | terminal game. |
| `sdl2-compat` | formula | layer:gaming | gaming | SDL2 compat shim. |
| `libslirp` | formula | layer:gaming | gaming | user-mode networking. |
| `riscv-openocd` | formula | obsolete | — | RISC-V debug; dropped (emulators/virtualization bucket). |
| `riscv-tools` | formula | obsolete | — | RISC-V toolchain; dropped (emulators/virtualization bucket). |
| `krunkit` | formula | obsolete | — | Krunkit emulator; dropped (emulators/virtualization bucket). |
| `turso` | formula | obsolete | — | Turso/SQLite server; dropped (emulators/virtualization bucket). |
| `gmp` | formula | dependency-only | — | transitive dep. |
| `libpng` | formula | dependency-only | — | transitive dep. |
| `gettext` | formula | dependency-only | — | transitive dep. |
| `glib` | formula | dependency-only | — | transitive dep. |
| `cairo` | formula | dependency-only | — | transitive dep. |
| `xz` | formula | dependency-only | — | transitive dep. |
| `libtiff` | formula | dependency-only | — | transitive dep. |
| `webp` | formula | dependency-only | — | transitive dep. |
| `gdk-pixbuf` | formula | dependency-only | — | transitive dep. |
| `harfbuzz` | formula | dependency-only | — | transitive dep. |
| `pango` | formula | dependency-only | — | transitive dep. |
| `librsvg` | formula | dependency-only | — | transitive dep. |
| `openssl@3` | formula | dependency-only | — | transitive dep. |
| `libsodium` | formula | dependency-only | — | transitive dep. |
| `libyaml` | formula | dependency-only | — | transitive dep. |
| `protobuf` | formula | dependency-only | — | transitive dep. |
| `aspell` | formula | dependency-only | — | transitive dep. |
| `autoconf` | formula | dependency-only | — | transitive dep. |
| `automake` | formula | dependency-only | — | transitive dep. |
| `libssh2` | formula | dependency-only | — | transitive dep. |
| `libgit2` | formula | dependency-only | — | transitive dep. |
| `bison` | formula | dependency-only | — | transitive dep. |
| `libtool` | formula | dependency-only | — | transitive dep. |
| `boost` | formula | dependency-only | — | transitive dep. |
| `mpfr` | formula | dependency-only | — | transitive dep. |
| `expat` | formula | dependency-only | — | transitive dep. |
| `libomp` | formula | dependency-only | — | transitive dep. |
| `fftw` | formula | dependency-only | — | transitive dep. |
| `isl` | formula | dependency-only | — | transitive dep. |
| `libmpc` | formula | dependency-only | — | transitive dep. |
| `jpeg-xl` | formula | dependency-only | — | transitive dep. |
| `p11-kit` | formula | dependency-only | — | transitive dep. |
| `gnutls` | formula | dependency-only | — | transitive dep. |
| `libusb` | formula | dependency-only | — | transitive dep. |
| `gpgme` | formula | dependency-only | — | transitive dep. |
| `pkgconf` | formula | dependency-only | — | transitive dep. |
| `krb5` | formula | dependency-only | — | transitive dep. |
| `libheif` | formula | dependency-only | — | transitive dep. |
| `leptonica` | formula | dependency-only | — | transitive dep. |
| `gobject-introspection` | formula | dependency-only | — | transitive dep. |
| `netpbm` | formula | dependency-only | — | transitive dep. |
| `icu4c@77` | formula | dependency-only | — | transitive dep. |
| `jpeg` | formula | dependency-only | — | transitive dep. |
| `libass` | formula | dependency-only | — | transitive dep. |
| `libfido2` | formula | dependency-only | — | transitive dep. |
| `libgccjit` | formula | dependency-only | — | transitive dep. |
| `libiconv` | formula | dependency-only | — | transitive dep. |
| `libsass` | formula | dependency-only | — | transitive dep. |
| `libxml++` | formula | dependency-only | — | transitive dep. |
| `libxt` | formula | dependency-only | — | transitive dep. |
| `msgpack` | formula | dependency-only | — | transitive dep. |
| `msgpack-cxx` | formula | dependency-only | — | transitive dep. |
| `tcl-tk` | formula | dependency-only | — | transitive dep. |
| `texinfo` | formula | dependency-only | — | transitive dep. |
| `zlib` | formula | dependency-only | — | transitive dep. |

## Casks

| name | kind | decision | layer | reason |
| --- | --- | --- | --- | --- |
| `font-fira-code-nerd-font` | cask | already-managed | base | in `config.toml`. |
| `wezterm` | cask | already-managed | base | in `config.toml`. |
| `font-fira-code` | cask | obsolete | — | superseded by nerd-font. |
| `alfred` | cask | obsolete | — | personal launcher; dropped (GUI apps bucket). |
| `appcleaner` | cask | layer:gui | gui | personal utility; kept. |
| `betterzip` | cask | layer:gui | gui | personal utility; kept. |
| `firefox` | cask | layer:gui | gui | personal browser; kept. |
| `karabiner-elements` | cask | obsolete | — | personal key remap; dropped (GUI apps bucket). |
| `letos` | cask | obsolete | — | personal utility; dropped (GUI apps bucket). |
| `macfuse` | cask | obsolete | — | FUSE support; dropped (GUI apps bucket). |
| `notion` | cask | obsolete | — | personal app; dropped (GUI apps bucket). |
| `onedrive` | cask | obsolete | — | personal sync; dropped (GUI apps bucket). |
| `openscad` | cask | obsolete | — | 3D CAD; dropped (GUI apps bucket). |
| `stats` | cask | obsolete | — | system monitor; dropped (GUI apps bucket). |
| `xquartz` | cask | obsolete | — | X11 server; dropped (GUI apps bucket). |
| `font-jetbrains-mono` | cask | obsolete | — | extra font; dropped (fonts bucket). |
| `font-opendyslexic` | cask | obsolete | — | extra font; dropped (fonts bucket). |
| `font-opendyslexic-nerd-font` | cask | obsolete | — | extra font; dropped (fonts bucket). |
| `font-source-code-pro` | cask | obsolete | — | extra font; dropped (fonts bucket). |
| `bitwarden-cli` | cask | base | base | credential manager; core security tooling. |
| `transmission` | cask | layer:media | media | torrent client GUI. |

## VS Code extensions

| name | kind | decision | layer | reason |
| --- | --- | --- | --- | --- |
| `ms-vscode.cpptools` | vscode-ext | layer:dev | dev | C/C++ tooling. |
| `rust-lang.rust-analyzer` | vscode-ext | layer:dev | dev | Rust tooling. |
| `golang.go` | vscode-ext | layer:dev | dev | Go tooling. |
| `ms-python.python` | vscode-ext | layer:dev | dev | Python tooling. |
| `ms-python.vscode-pylance` | vscode-ext | layer:dev | dev | Python language server. |
| `sumneko.lua` | vscode-ext | layer:dev | dev | Lua tooling. |
| `redhat.vscode-yaml` | vscode-ext | layer:dev | dev | YAML tooling. |
| `dbaeumer.vscode-eslint` | vscode-ext | layer:dev | dev | ESLint. |
| `esbenp.prettier-vscode` | vscode-ext | layer:dev | dev | Prettier. |

## go / cargo / npm

| name | kind | decision | layer | reason |
| --- | --- | --- | --- | --- |
| `go "cmd/go"` | go | mise-tool | dev | in mise. |
| `go "cmd/gofmt"` | go | mise-tool | dev | in mise. |
| `cargo "cargo-audit"` | cargo | mise-tool | dev | in mise. |
| `cargo "cargo-llvm-cov"` | cargo | mise-tool | dev | in mise. |
| `cargo "cargo-toml-lint"` | cargo | mise-tool | dev | in mise. |
| `npm "corepack"` | npm | mise-tool | dev | in mise. |

## Resolved ask rows

The 28 `ask` rows were presented to the user as one grouped question and
resolved as follows:

1. **Emulators / virtualization (9) → `obsolete`:** `d12frosted/emacs-plus`,
   `libsql/sqld`, `riscv-software-src/riscv` (+ `riscv-openocd`,
   `riscv-tools`), `slp/krunkit` (+ `krunkit`), `tursodatabase/tap`
   (+ `turso`). Dropped.
2. **Personal GUI apps (12):** `appcleaner`, `betterzip`, `firefox` →
   `layer:gui` (new layer, created in a later task); `alfred`,
   `karabiner-elements`, `letos`, `macfuse`, `notion`, `onedrive`,
   `openscad`, `stats`, `xquartz` → `obsolete` (dropped).
3. **Extra fonts (4) → `obsolete`:** `font-jetbrains-mono`,
   `font-opendyslexic`, `font-opendyslexic-nerd-font`,
   `font-source-code-pro`. Dropped.
4. **Credential manager (1) → `base`:** `bitwarden-cli` (core security
   tooling, alongside gnupg/ykman/ykpers).
5. **Zsh plugins (2) → `base`:** `zsh-completions`,
   `zsh-syntax-highlighting` (loaded as zinit snippets in `dotfiles/zshrc`).
