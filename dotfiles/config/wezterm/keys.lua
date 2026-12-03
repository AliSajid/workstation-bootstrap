-- Key bindings for wezterm.lua. WezTerm's default bindings are disabled, so
-- this file is the complete list.
--
-- Leader is Ctrl-Space. Leader keys follow Neovim's window vocabulary:
--   h/j/k/l  move between panes     s / v  split like :split / :vsplit
--   r        resize mode            z      zoom pane      x  close pane
--   t/n/p    new/next/previous tab  w / N  pick/new workspace
--   f        launcher               [      copy mode (vim keys, y to yank)

local wezterm = require "wezterm"
local act = wezterm.action

-- Session save/restore (https://github.com/MLFlexer/resurrect.wezterm).
-- WezTerm downloads the plugin on first load; saving is always explicit.
local resurrect = wezterm.plugin.require "https://github.com/MLFlexer/resurrect.wezterm"

local function save_workspace()
  resurrect.save_state(resurrect.workspace_state.get_workspace_state())
end

local function restore_session(win, pane)
  resurrect.fuzzy_load(win, pane, function(id, _)
    local kind = string.match(id, "^([^/]+)") -- "workspace", "window", or "tab"
    id = string.match(id, "([^/]+)$")
    id = string.match(id, "(.+)%..+$") -- strip the file extension
    local opts = {
      relative = true,
      restore_text = true,
      on_pane_restore = resurrect.tab_state.default_on_pane_restore,
    }
    if kind == "workspace" then
      resurrect.workspace_state.restore_workspace(resurrect.load_state(id, "workspace"), opts)
    elseif kind == "window" then
      resurrect.window_state.restore_window(pane:window(), resurrect.load_state(id, "window"), opts)
    elseif kind == "tab" then
      resurrect.tab_state.restore_tab(pane:tab(), resurrect.load_state(id, "tab"), opts)
    end
  end)
end

local keys = {
  -- Panes (leader). Orientation matches Neovim: s = stacked, v = side by side.
  { key = "s", mods = "LEADER", action = act.SplitVertical { domain = "CurrentPaneDomain" } },
  { key = "v", mods = "LEADER", action = act.SplitHorizontal { domain = "CurrentPaneDomain" } },
  { key = "h", mods = "LEADER", action = act.ActivatePaneDirection "Left" },
  { key = "j", mods = "LEADER", action = act.ActivatePaneDirection "Down" },
  { key = "k", mods = "LEADER", action = act.ActivatePaneDirection "Up" },
  { key = "l", mods = "LEADER", action = act.ActivatePaneDirection "Right" },
  { key = "r", mods = "LEADER", action = act.ActivateKeyTable { name = "resize_pane", one_shot = false } },
  { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  { key = "x", mods = "LEADER", action = act.CloseCurrentPane { confirm = false } },
  { key = "[", mods = "LEADER", action = act.ActivateCopyMode },

  -- Tabs (leader).
  { key = "t", mods = "LEADER", action = act.SpawnTab "CurrentPaneDomain" },
  { key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
  { key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },

  -- Workspaces and launcher (leader).
  { key = "w", mods = "LEADER", action = act.ShowLauncherArgs { flags = "FUZZY|WORKSPACES" } },
  { key = "N", mods = "LEADER|SHIFT", action = act.SwitchToWorkspace },
  { key = "f", mods = "LEADER", action = act.ShowLauncher },

  -- Tabs (platform-style shortcuts).
  { key = "Tab", mods = "CTRL", action = act.ActivateTabRelative(1) },
  { key = "Tab", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },
  { key = "[", mods = "SUPER|SHIFT", action = act.ActivateTabRelative(-1) },
  { key = "]", mods = "SUPER|SHIFT", action = act.ActivateTabRelative(1) },
  { key = "1", mods = "SUPER", action = act.ActivateTab(0) },
  { key = "2", mods = "SUPER", action = act.ActivateTab(1) },
  { key = "3", mods = "SUPER", action = act.ActivateTab(2) },
  { key = "4", mods = "SUPER", action = act.ActivateTab(3) },
  { key = "5", mods = "SUPER", action = act.ActivateTab(4) },
  { key = "6", mods = "SUPER", action = act.ActivateTab(5) },
  { key = "7", mods = "SUPER", action = act.ActivateTab(6) },
  { key = "8", mods = "SUPER", action = act.ActivateTab(7) },
  { key = "9", mods = "SUPER", action = act.ActivateTab(-1) },
  { key = "T", mods = "SUPER", action = act.SpawnTab "CurrentPaneDomain" },
  { key = "W", mods = "SUPER", action = act.CloseCurrentTab { confirm = true } },

  -- Font size.
  { key = "=", mods = "CTRL", action = act.IncreaseFontSize },
  { key = "-", mods = "CTRL", action = act.DecreaseFontSize },
  { key = "0", mods = "CTRL", action = act.ResetFontSize },

  -- Clipboard.
  { key = "c", mods = "SUPER", action = act.CopyTo "Clipboard" },
  { key = "v", mods = "SUPER", action = act.PasteFrom "Clipboard" },

  -- Application. Uppercase letters with CTRL mean Ctrl-Shift-<letter>, so
  -- these leave Ctrl-<letter> to the shell and Neovim.
  { key = "Q", mods = "CTRL", action = act.QuitApplication },
  { key = "H", mods = "CTRL", action = act.HideApplication },
  { key = "R", mods = "SUPER|SHIFT", action = act.ReloadConfiguration },
  { key = "F", mods = "CTRL", action = act.Search "CurrentSelectionOrEmptyString" },
  { key = "L", mods = "CTRL", action = act.ShowDebugOverlay },
  { key = "K", mods = "CTRL", action = act.ClearScrollback "ScrollbackOnly" },

  -- Scrolling.
  { key = "PageUp", mods = "SHIFT", action = act.ScrollByPage(-1) },
  { key = "PageDown", mods = "SHIFT", action = act.ScrollByPage(1) },

  -- Sessions (resurrect).
  { key = "w", mods = "ALT", action = wezterm.action_callback(save_workspace) },
  { key = "W", mods = "ALT", action = resurrect.window_state.save_window_action() },
  { key = "T", mods = "ALT", action = resurrect.tab_state.save_tab_action() },
  {
    key = "s",
    mods = "ALT",
    action = wezterm.action_callback(function(win, pane)
      save_workspace()
      win:perform_action(resurrect.window_state.save_window_action(), pane)
    end),
  },
  { key = "r", mods = "ALT", action = wezterm.action_callback(restore_session) },
}

-- Only the resize table is custom; copy_mode and search_mode are WezTerm's
-- defaults (they apply because they are not redefined here).
local resize_step = 1
local key_tables = {
  resize_pane = {
    { key = "h", action = act.AdjustPaneSize { "Left", resize_step } },
    { key = "j", action = act.AdjustPaneSize { "Down", resize_step } },
    { key = "k", action = act.AdjustPaneSize { "Up", resize_step } },
    { key = "l", action = act.AdjustPaneSize { "Right", resize_step } },
    { key = "LeftArrow", action = act.AdjustPaneSize { "Left", resize_step } },
    { key = "DownArrow", action = act.AdjustPaneSize { "Down", resize_step } },
    { key = "UpArrow", action = act.AdjustPaneSize { "Up", resize_step } },
    { key = "RightArrow", action = act.AdjustPaneSize { "Right", resize_step } },
    { key = "Escape", action = act.PopKeyTable },
  },
}

return { keys = keys, key_tables = key_tables }
