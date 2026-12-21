-- ~/.config/wezterm/wezterm.lua. Managed by workstation-bootstrap
-- (dotfiles/config/wezterm/). Key bindings live in keys.lua next to this file.
--
-- No PATH or shell overrides: WezTerm starts the login shell, and the shell
-- plus mise set up the environment.

local wezterm = require "wezterm"
local bindings = require "keys"

local config = wezterm.config_builder()

-- ---------------------------------------------------------------------------
-- Appearance
-- ---------------------------------------------------------------------------

-- Installed by bootstrap (brew-cask:font-fira-code-nerd-font). WezTerm's
-- built-in fallbacks (JetBrains Mono, Nerd Font Symbols, Noto Color Emoji)
-- cover anything it lacks, so no extra fallback fonts are listed.
config.font = wezterm.font "FiraCode Nerd Font"
config.font_size = 15.0

-- Same palette as Neovim's colorscheme (catppuccin-frappe).
config.color_scheme = "Catppuccin Frappe"

config.enable_tab_bar = true

-- ---------------------------------------------------------------------------
-- Keys
--
-- Only the bindings in keys.lua exist. Ctrl-h/j/k/l are deliberately unbound:
-- they reach the shell unchanged and reach Neovim for split navigation.
-- Copy mode and search mode use WezTerm's built-in vim-style tables.
-- ---------------------------------------------------------------------------

config.disable_default_key_bindings = true
config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 1000 }
config.keys = bindings.keys
config.key_tables = bindings.key_tables

-- ---------------------------------------------------------------------------
-- Behavior
-- ---------------------------------------------------------------------------

-- Close panes running only a shell without asking.
config.skip_close_confirmation_for_processes_named = { "bash", "sh", "zsh", "fish", "nu", "tmux" }

-- Right status: current workspace, plus the active key table (e.g. resize_pane).
wezterm.on("update-status", function(window, _)
  local status = window:active_workspace()
  local key_table = window:active_key_table()
  if key_table then
    status = status .. "  [" .. key_table .. "]"
  end
  window:set_right_status(status)
end)

return config
