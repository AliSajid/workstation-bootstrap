#!/usr/bin/env bash
#
# preflight.sh — diagnose (and optionally fix) a no-op `mise bootstrap`.
#
# This repository is mise's global config: bootstrap links ~/.config/mise to
# the checkout, so the repository's config.toml is loaded only *after* that
# link exists. On a machine that already has a real ~/.config/mise directory
# (for example a migrated Mac), a bare `mise bootstrap` reads that stale
# directory instead of the repository, so it appears to do nothing beyond
# "simple tools". mise cannot run a pre-link check itself, so this standalone
# script does it.
#
# It never deletes anything. With --apply it moves a stale directory aside
# (idempotently); otherwise it only prints the commands to run.
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/AliSajid/workstation-bootstrap.git}"
PROFILE="${PROFILE:-personal-mac}"
CONFIG_DIR="${MISE_CONFIG_DIR:-$HOME/.config/mise}"
APPLY=0
if [ "${1:-}" = "--apply" ]; then APPLY=1; fi

link_cmd() {
  printf '  mise -E %s bootstrap %s --from %s --from-dir %s --config-dir .\n' \
    "$PROFILE" "$1" "$REPO_URL" "$(pwd)"
}

if [ -L "$CONFIG_DIR" ]; then
  echo "OK: $CONFIG_DIR is a symlink -> $(readlink "$CONFIG_DIR")"
  echo "The repository is already linked as the global mise config."
  echo "To pick up repository changes:"
  link_cmd "--update"
  exit 0
fi

if [ ! -e "$CONFIG_DIR" ]; then
  echo "OK: $CONFIG_DIR does not exist (fresh machine)."
  echo "Link the repository and apply the profile:"
  link_cmd "--dry-run"
  link_cmd "--save-env"
  exit 0
fi

echo "PROBLEM: $CONFIG_DIR is a regular directory, not a symlink to the repo."
echo "A bare 'mise bootstrap' reads this stale config, not the repository's"
echo "config.toml, so it appears to do nothing beyond simple tools."
echo
echo "Contents of $CONFIG_DIR:"
ls -la "$CONFIG_DIR"
echo
echo "Reconcile by moving it aside, then linking the repository."
echo "This never deletes anything."
if [ "$APPLY" -eq 1 ]; then
  aside="$CONFIG_DIR.pre-bootstrap"
  if [ -e "$aside" ]; then aside="$CONFIG_DIR.pre-bootstrap.$(date +%Y%m%d%H%M%S)"; fi
  echo "Moving $CONFIG_DIR -> $aside"
  mv "$CONFIG_DIR" "$aside"
  echo
  echo "Now link the repository and apply the profile:"
  link_cmd "--dry-run"
  link_cmd "--save-env"
else
  echo
  echo "  mv $CONFIG_DIR $CONFIG_DIR.pre-bootstrap"
  link_cmd "--dry-run"
  link_cmd "--save-env"
  echo
  echo "Re-run with --apply to move the directory aside automatically."
fi
