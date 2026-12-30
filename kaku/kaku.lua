local wezterm = require 'wezterm'

local function resolve_bundled_config()
  local resource_dir = wezterm.executable_dir:gsub('MacOS/?$', 'Resources')
  local bundled = resource_dir .. '/kaku.lua'
  local f = io.open(bundled, 'r')
  if f then
    f:close()
    return bundled
  end

  local dev_bundled = wezterm.executable_dir .. '/../../assets/macos/Kaku.app/Contents/Resources/kaku.lua'
  f = io.open(dev_bundled, 'r')
  if f then
    f:close()
    return dev_bundled
  end

  local app_bundled = '/Applications/Kaku.app/Contents/Resources/kaku.lua'
  f = io.open(app_bundled, 'r')
  if f then
    f:close()
    return app_bundled
  end

  local home = os.getenv('HOME') or ''
  local home_bundled = home .. '/Applications/Kaku.app/Contents/Resources/kaku.lua'
  f = io.open(home_bundled, 'r')
  if f then
    f:close()
    return home_bundled
  end

  return nil
end

local config = {}
local bundled = resolve_bundled_config()
local bundled_update_right_status = nil

if bundled then
  -- 接管内置 update-right-status 回调，避免它在每次刷新时先调用
  -- window:set_right_status('') 或覆盖为纯时钟导致右上角闪烁。
  local orig_wezterm_on = wezterm.on
  local intercepted = pcall(function()
    wezterm.on = function(event, callback)
      if event == 'update-right-status' then
        bundled_update_right_status = callback
        return
      end
      return orig_wezterm_on(event, callback)
    end
  end)
  local ok, loaded = pcall(dofile, bundled)
  if intercepted then
    pcall(function() wezterm.on = orig_wezterm_on end)
  end
  if ok and type(loaded) == 'table' then
    config = loaded
  else
    wezterm.log_error('Kaku: failed to load bundled defaults from ' .. bundled)
  end
else
  wezterm.log_error('Kaku: bundled defaults not found')
end

-- New installs start in Kaku Dark. Pick another theme in Settings, or change this line:
-- 'Kaku Light', or 'Auto' to follow macOS appearance.
config.color_scheme = 'Kaku Dark'

-- User overrides:
-- Kaku intentionally keeps WezTerm-compatible Lua API names
-- for maximum compatibility, so `wezterm.*` here is expected.
-- Full API docs: https://wezfurlong.org/wezterm/config/lua/
-- Kaku options:  https://github.com/tw93/Kaku/blob/main/docs/configuration.md
--
-- Changes apply automatically when you save this file.
-- Every example below differs from the default, so uncommenting it takes effect.
--
-- 1) Font family and size (default: JetBrains Mono, size auto 15/17)
-- config.font = wezterm.font('Menlo')
-- config.font_size = 16.0
-- config.line_height = 1.1  -- default 1.28; use 1.0-1.1 if QR codes or TUI charts look stretched
--
-- 2) Color scheme (a fixed scheme disables light/dark auto switching)
-- config.color_scheme = 'Catppuccin Mocha'
--
-- 3) Window size and padding (default: 110x22, 40px sides, 0 bottom)
-- config.initial_cols = 120
-- config.initial_rows = 30
-- config.window_padding = { left = '24px', right = '24px', top = '40px', bottom = '20px' }
--
-- 4) Window transparency and blur
-- config.window_background_opacity = 0.95            -- opacity, 0.0 to 1.0
-- config.macos_window_background_blur = 20           -- blur radius, integer 0 to 100
--
-- 5) Selection and quit behavior
-- config.copy_on_select = false                      -- default true
-- config.window_close_confirmation = 'NeverPrompt'   -- default 'SmartPrompt'
--
-- 6) Default shell/program (default: your login shell)
-- config.default_prog = { '/opt/homebrew/bin/fish', '-l' }
--
-- 7) Cursor and scrollback
-- config.default_cursor_style = 'SteadyBlock'        -- default 'BlinkingBar'
-- config.cursor_blink_rate = 0                       -- 0 disables blinking; default 500
-- config.scrollback_lines = 20000                    -- default 10000
-- config.file_link_editor = 'zed'                    -- opens path[:line[:column]]
--
-- 8) Tab bar
-- config.tab_bar_at_bottom = false                   -- default true
-- config.hide_tab_bar_if_only_one_tab = false        -- default true
-- config.tab_title_show_basename_only = true
-- config.tab_title_show_foreground_process = true    -- show "dirname·codex" while commands run
--
-- 9) Tab key completion (default 'suggestion_first': Tab accepts the inline suggestion)
-- config.smart_tab_mode = 'completion_first'
--
-- 10) Working directory inheritance (default: all true)
-- config.window_inherit_working_directory = false
-- config.tab_inherit_working_directory = false
-- config.split_pane_inherit_working_directory = false
--
-- 11) Split pane
-- config.split_pane_gap = 6                          -- default 2
-- config.inactive_pane_hsb = { hue = 0.95, saturation = 1.0, brightness = 0.9 }
--
-- 12) Fullscreen (set false if you use yabai/AeroSpace tiling)
-- config.native_macos_fullscreen_mode = false
--
-- 13) Add a key binding (defaults: docs/keybindings.md)
-- table.insert(config.keys, {
--   key = 'k',
--   mods = 'CMD|SHIFT',
--   action = wezterm.action.ClearScrollback('ScrollbackAndViewport'),
-- })
--
-- AI assistant settings (provider, model, API key) live in
-- ~/.config/kaku/assistant.toml, not in this file.

-- ========================================================
-- 1:1 还原 iTerm2 原装舒适配色方案
-- ========================================================
config.color_schemes = config.color_schemes or {}
config.color_schemes['iTerm Classic'] = {
  background = '#000000',     -- 纯黑背景 (Pitch Black)
  foreground = '#BBBBBB',     -- 柔和浅灰文字 (护眼耐看，久看重视感强)
  cursor_bg = '#BBBBBB',
  cursor_fg = '#000000',
  cursor_border = '#BBBBBB',
  selection_bg = '#B5D5FF',  -- 经典 Mac 天蓝选中底色
  selection_fg = '#000000',  -- 选中文本自动变黑

  -- iTerm 原装标准 16 色
  ansi = {
    '#000000', '#BB0000', '#00BB00', '#BBBB00',
    '#0000BB', '#BB00BB', '#00BBBB', '#BBBBBB',
  },
  brights = {
    '#555555', '#FF5555', '#55FF55', '#FFFF55',
    '#5555FF', '#FF55FF', '#55FFFF', '#FFFFFF',
  },
}

-- 应用 iTerm 经典配色
config.color_scheme = 'iTerm Classic'

-- 字体与排版：还原你 iTerm2 最舒服的 MesloLGSDZ Nerd Font
config.font = wezterm.font_with_fallback({ 'MesloLGSDZ Nerd Font', 'JetBrains Mono' })
config.font_size = 14.0       -- 适度紧凑精致（从原来的 18 调整为 14）
config.line_height = 1.18      -- 舒适阅读行高（从原来的 1.3 调整为 1.18）

config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.macos_global_hotkey = { key = 'Space', mods = 'SHIFT' }
config.macos_global_hotkey_mode = 'Ordinary'
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_title_show_foreground_process = true
config.macos_global_hotkey_hide_on_focus_loss = false
config.remote = { enabled = true }
config.file_link_editor = 'zed'
config.notification_handling = 'SuppressFromFocusedPane'

-- 快速选择终端输出中的路径、URL 等内容。
table.insert(config.keys, {
  key = 'u',
  mods = 'CMD|SHIFT',
  action = wezterm.action.QuickSelect,
})

-- ========================================================
-- Vim 键盘阅读模式：Ctrl+l + [（兼容中文全角【）
-- - 在 tmux/screen/zellij 内：Ctrl+l 直接透传给复用器，不冲突
-- - 在普通 shell / 日志界面：进入 Kaku 原生 Vim Copy Mode（j/k/↑/↓/C-u/C-d///v/y/q）
-- - 在全屏 TUI（如 dsh-tui）：进入 tui_read 键表（j/k/↑/↓ 微调、C-u/C-d 翻页、c 复制、q/Esc 退出）
-- - 连按两次 Ctrl+l：透传原始 Ctrl+l（清屏）
-- ========================================================
local function foreground_basename(pane)
  local ok, path = pcall(function() return pane:get_foreground_process_name() end)
  if ok and type(path) == 'string' and path ~= '' then
    return path:match('[^/]+$') or ''
  end
  return ''
end

local function is_multiplexer_pane(pane)
  local name = foreground_basename(pane)
  return name == 'tmux' or name == 'screen' or name == 'zellij'
end

local function should_use_tui_read(pane)
  local ok, is_alt = pcall(function() return pane:is_alt_screen_active() end)
  if not ok or not is_alt then return false end
  local name = foreground_basename(pane)
  if name == 'vim' or name == 'nvim' or name == 'vi' or name == 'less' or name == 'man' then
    return false
  end
  return true
end

local tui_read_pane_by_window = {}

local function window_key(win)
  local ok, id = pcall(function() return win:window_id() end)
  return ok and id or win
end

local function pane_id_of(pane)
  if not pane then return nil end
  local ok, id = pcall(function() return pane:pane_id() end)
  return ok and id or nil
end

local function exit_tui_read_if_stale(win, pane)
  local ok_kt, key_table = pcall(function() return win:active_key_table() end)
  local wkey = window_key(win)
  if not ok_kt or key_table ~= 'tui_read' then
    tui_read_pane_by_window[wkey] = nil
    return false
  end
  local expected_pane_id = tui_read_pane_by_window[wkey]
  local current_pane_id = pane_id_of(pane)
  if not pane or (expected_pane_id and current_pane_id ~= expected_pane_id) or not should_use_tui_read(pane) then
    tui_read_pane_by_window[wkey] = nil
    pcall(function() win:perform_action(wezterm.action.PopKeyTable, pane) end)
    return true
  end
  return false
end

local function tui_read_action(action, fallback_key)
  return wezterm.action_callback(function(win, pane)
    if exit_tui_read_if_stale(win, pane) then
      if fallback_key then
        win:perform_action(wezterm.action.SendKey(fallback_key), pane)
      end
      return
    end
    win:perform_action(action, pane)
  end)
end

local function enter_reading_mode(win, pane)
  if should_use_tui_read(pane) then
    tui_read_pane_by_window[window_key(win)] = pane_id_of(pane)
    win:perform_action(
      wezterm.action.ActivateKeyTable({
        name = 'tui_read',
        one_shot = false,
        replace_current = true,
      }),
      pane
    )
  else
    tui_read_pane_by_window[window_key(win)] = nil
    win:perform_action(wezterm.action.ActivateCopyMode, pane)
  end
end

table.insert(config.keys, {
  key = 'l',
  mods = 'CTRL',
  action = wezterm.action_callback(function(win, pane)
    if is_multiplexer_pane(pane) then
      win:perform_action(wezterm.action.SendKey({ key = 'l', mods = 'CTRL' }), pane)
      return
    end
    win:perform_action(
      wezterm.action.ActivateKeyTable({
        name = 'read_prefix',
        one_shot = true,
        timeout_milliseconds = 1500,
      }),
      pane
    )
  end),
})

config.key_tables = config.key_tables or {}

config.key_tables.read_prefix = {
  { key = '[', mods = 'NONE', action = wezterm.action_callback(enter_reading_mode) },
  { key = '【', mods = 'NONE', action = wezterm.action_callback(enter_reading_mode) },
  { key = 'l', mods = 'CTRL', action = wezterm.action.SendKey({ key = 'l', mods = 'CTRL' }) },
  { key = 'Escape', mods = 'NONE', action = wezterm.action.PopKeyTable },
  { key = 'q', mods = 'NONE', action = wezterm.action.PopKeyTable },
}

config.key_tables.tui_read = {
  -- 标准 Vim 翻页：Ctrl+U/Ctrl+D、Ctrl+B/Ctrl+F、PageUp/PageDown（不再绑裸字母 u/d/b/f/Space）
  { key = 'u', mods = 'CTRL', action = tui_read_action(wezterm.action.SendKey({ key = 'PageUp' }), { key = 'u', mods = 'CTRL' }) },
  { key = 'd', mods = 'CTRL', action = tui_read_action(wezterm.action.SendKey({ key = 'PageDown' }), { key = 'd', mods = 'CTRL' }) },
  { key = 'b', mods = 'CTRL', action = tui_read_action(wezterm.action.SendKey({ key = 'PageUp' }), { key = 'b', mods = 'CTRL' }) },
  { key = 'f', mods = 'CTRL', action = tui_read_action(wezterm.action.SendKey({ key = 'PageDown' }), { key = 'f', mods = 'CTRL' }) },
  { key = 'PageUp', mods = 'NONE', action = tui_read_action(wezterm.action.SendKey({ key = 'PageUp' }), { key = 'PageUp' }) },
  { key = 'PageDown', mods = 'NONE', action = tui_read_action(wezterm.action.SendKey({ key = 'PageDown' }), { key = 'PageDown' }) },
  -- SGR 鼠标滚轮事件，用于 dsh-tui 等全屏 TUI 逐行微调滚动（标准 Vim k/j + 方向键）
  { key = 'k', mods = 'NONE', action = tui_read_action(wezterm.action.SendString('\x1b[<64;5;5M'), { key = 'k' }) },
  { key = 'j', mods = 'NONE', action = tui_read_action(wezterm.action.SendString('\x1b[<65;5;5M'), { key = 'j' }) },
  { key = 'UpArrow', mods = 'NONE', action = tui_read_action(wezterm.action.SendString('\x1b[<64;5;5M'), { key = 'UpArrow' }) },
  { key = 'DownArrow', mods = 'NONE', action = tui_read_action(wezterm.action.SendString('\x1b[<65;5;5M'), { key = 'DownArrow' }) },
  -- 从 TUI 滚动模式切到原生 Copy Mode 选字复制
  {
    key = 'c',
    mods = 'NONE',
    action = tui_read_action(wezterm.action.Multiple({
      wezterm.action.PopKeyTable,
      wezterm.action.ActivateCopyMode,
    }), { key = 'c' }),
  },
  {
    key = '[',
    mods = 'NONE',
    action = tui_read_action(wezterm.action.Multiple({
      wezterm.action.PopKeyTable,
      wezterm.action.ActivateCopyMode,
    }), { key = '[' }),
  },
  {
    key = '【',
    mods = 'NONE',
    action = tui_read_action(wezterm.action.Multiple({
      wezterm.action.PopKeyTable,
      wezterm.action.ActivateCopyMode,
    }), { key = '【' }),
  },
  { key = 'q', mods = 'NONE', action = wezterm.action.PopKeyTable },
  { key = 'Escape', mods = 'NONE', action = wezterm.action.PopKeyTable },
  { key = 'i', mods = 'NONE', action = wezterm.action.PopKeyTable },
  { key = 'c', mods = 'CTRL', action = wezterm.action.PopKeyTable },
}

-- 在保留 Kaku/WezTerm 默认 Vim Copy Mode 键位的基础上补齐 / 搜索和 n/N 跳转。
if wezterm.gui then
  local ok_kt, defaults = pcall(wezterm.gui.default_key_tables)
  if ok_kt and defaults and defaults.copy_mode then
    local copy_mode = defaults.copy_mode
    table.insert(copy_mode, {
      key = '/',
      mods = 'NONE',
      action = wezterm.action.Search({ CaseInSensitiveString = '' }),
    })
    table.insert(copy_mode, {
      key = '?',
      mods = 'NONE',
      action = wezterm.action.Search({ CaseInSensitiveString = '' }),
    })
    table.insert(copy_mode, {
      key = 'n',
      mods = 'NONE',
      action = wezterm.action.CopyMode('NextMatch'),
    })
    table.insert(copy_mode, {
      key = 'N',
      mods = 'SHIFT',
      action = wezterm.action.CopyMode('PriorMatch'),
    })
    config.key_tables.copy_mode = copy_mode
  end
end

-- dsh-tui 由 Node 启动，用前台进程的脚本入口补全 Kaku 的标签标题。
local bundled_process_title = kaku_foreground_process_title
if type(bundled_process_title) == 'function' then
  kaku_foreground_process_title = function(pane)
    local title = bundled_process_title(pane)
    if title ~= 'node' then return title end

    local ok, entry = pcall(function()
      local mux_pane = wezterm.mux.get_pane(pane.pane_id)
      local process = mux_pane and mux_pane:get_foreground_process_info()
      local script = process and process.argv and process.argv[2]
      return type(script) == 'string' and script:match('[^/]+$')
    end)
    if ok and (entry == 'dsh-tui' or entry == 'dsh-tui.js') then
      return 'dsh-tui'
    end
    return title
  end
end

-- ========================================================
-- 输入法默认值：仅在进入指定程序或新标签页时设置一次。
-- 未指定程序继承当前输入法；统一规则在 ~/.config/imeswitch/kaku.lua。
-- ========================================================
local imeswitch_path = (os.getenv('HOME') or '') .. '/.config/imeswitch/kaku.lua'
local ok_ime, ime_init = pcall(dofile, imeswitch_path)
if ok_ime and type(ime_init) == 'function' then
  ime_init(wezterm)
end

-- 顶部状态栏：每 3 秒采样一次，多个窗口共用结果。
local last_sample_started = 0
local sampling = false
local previous_network = {}
local previous_network_time
local cpu_percent, download_rate, upload_rate
local memory_status, disk_status

local function format_rate(bytes_per_second)
  if bytes_per_second >= 1000000000 then
    return string.format('%.1f GB/s', bytes_per_second / 1000000000)
  elseif bytes_per_second >= 1000000 then
    return string.format('%.1f MB/s', bytes_per_second / 1000000)
  end
  return string.format('%.1f KB/s', bytes_per_second / 1000)
end

local function format_memory_status(output)
  local total = tonumber(output:match('hw%.memsize:%s*(%d+)'))
  local page_size = tonumber(output:match('page size of (%d+) bytes'))
  local anonymous = tonumber(output:match('Anonymous pages:%s*(%d+)'))
  local purgeable = tonumber(output:match('Pages purgeable:%s*(%d+)'))
  local wired = tonumber(output:match('Pages wired down:%s*(%d+)'))
  local compressed = tonumber(output:match('Pages occupied by compressor:%s*(%d+)'))
  if total and page_size and anonymous and purgeable and wired and compressed then
    -- 用匿名页扣除可清除页估算应用内存，再加上固定页和压缩器实际占用。
    local used = (math.max(0, anonymous - purgeable) + wired + compressed) * page_size
    local gibibyte = 1024 ^ 3
    return string.format('RAM %.1f/%.0fG', used / gibibyte, total / gibibyte)
  end
end

local function format_disk_status(output)
  local total, available = output:match('/dev/%S+%s+(%d+)%s+%d+%s+(%d+)%s+%d+%%')
  if total and tonumber(total) > 0 then
    -- APFS 卷共享容量，用总容量减去可用空间计算整个启动盘的占用。
    return string.format('Disk %.0f%%', 100 * (1 - tonumber(available) / tonumber(total)))
  end
end

local READ_MODE_BADGES = {
  read_prefix = { text = ' ⌨️ ^L ', bg = '#a57705', fg = '#000000' },
  tui_read = { text = ' 📖 READ (C-u/d·C-b/f·j/k·c·q/Esc) ', bg = '#2075c7', fg = '#ffffff' },
  copy_mode = { text = ' 📖 COPY (j/k·/·v·y·q/Esc) ', bg = '#728905', fg = '#ffffff' },
  search_mode = { text = ' 🔍 SEARCH ', bg = '#a57705', fg = '#000000' },
}

local bundled_window_proxies = {}
local function wrap_window_without_right_status(window)
  local ok_id, win_id = pcall(function() return window:window_id() end)
  local key = ok_id and win_id or window
  local entry = bundled_window_proxies[key]
  if not entry then
    local state = { target = window }
    local proxy
    proxy = setmetatable({}, {
      __index = function(_, k)
        if k == 'set_right_status' then
          return function() end
        end
        local target = state.target
        local value = target[k]
        if type(value) == 'function' then
          return function(self, ...)
            if self == proxy then
              return value(target, ...)
            end
            return value(self, ...)
          end
        end
        return value
      end,
    })
    entry = { state = state, proxy = proxy }
    bundled_window_proxies[key] = entry
  else
    entry.state.target = window
  end
  return entry.proxy
end

local last_right_status_by_window = {}
local function show_system_status(window)
  local fields = {}
  if cpu_percent then
    fields[#fields + 1] = string.format('CPU %d%%', cpu_percent)
  end
  if memory_status then fields[#fields + 1] = memory_status end
  if disk_status then fields[#fields + 1] = disk_status end
  if download_rate then
    fields[#fields + 1] = '↓ ' .. format_rate(download_rate)
    fields[#fields + 1] = '↑ ' .. format_rate(upload_rate)
  end
  fields[#fields + 1] = wezterm.strftime('%H:%M')
  local stats = ' ' .. table.concat(fields, '  ') .. ' '

  local ok_kt, key_table = pcall(function() return window:active_key_table() end)
  local badge = ok_kt and key_table and READ_MODE_BADGES[key_table] or nil
  local rendered
  if badge then
    rendered = wezterm.format({
      { Background = { Color = badge.bg } },
      { Foreground = { Color = badge.fg } },
      { Attribute = { Intensity = 'Bold' } },
      { Text = badge.text },
      'ResetAttributes',
      { Text = stats },
    })
  else
    rendered = stats
  end

  local ok_id, win_id = pcall(function() return window:window_id() end)
  local key = ok_id and win_id or window
  if last_right_status_by_window[key] == rendered then
    return
  end
  last_right_status_by_window[key] = rendered
  window:set_right_status(rendered)
end

-- 切换阅读模式键表或切换标签页/分屏时：先清理过期的 tui_read，再刷新右侧状态栏提示。
wezterm.on('update-status', function(window, pane)
  exit_tui_read_if_stale(window, pane)
  show_system_status(window)
end)

-- 统一接管右侧状态栏：先执行内置副作用（屏蔽其 set_right_status），再按需刷新系统状态。
wezterm.on('update-right-status', function(window, pane)
  if bundled_update_right_status then
    pcall(bundled_update_right_status, wrap_window_without_right_status(window), pane)
  end
  exit_tui_read_if_stale(window, pane)
  show_system_status(window)
  local now = os.time()
  if sampling or (now >= last_sample_started and now - last_sample_started < 3) then
    return
  end
  last_sample_started = now
  sampling = true
  local ran, _, output = pcall(wezterm.run_child_process, {
    '/bin/sh', '-c', [[
      /usr/sbin/iostat -C -n 0 -c 2 -w 1
      /usr/sbin/sysctl hw.memsize
      /usr/bin/vm_stat
      /bin/df -kP /System/Volumes/Data
      /usr/sbin/netstat -ibn
    ]],
  })
  sampling = false

  local idle_percent
  local network = {}
  local received, sent = 0, 0
  local sampled_at = os.time()
  local elapsed = previous_network_time and sampled_at - previous_network_time or 0
  local has_network_delta = false
  if ran and output then
    for line in output:gmatch('[^\n]+') do
      -- iostat 的第二行数据是最近一秒的 CPU 采样。
      local idle = line:match('^%s*%d+%s+%d+%s+(%d+)%s+[%d.]+%s+[%d.]+%s+[%d.]+%s*$')
      if idle then idle_percent = tonumber(idle) end

      -- 只读 en 接口的链路层计数，避免重复计算 IP 地址和 VPN 隧道。
      local interface = line:match('^(en%d+)%s+%d+%s+<Link#%d+>')
      if interface then
        local input_bytes, output_bytes = line:match('(%d+)%s+%d+%s+%d+%s+(%d+)%s+%d+%s*$')
        if input_bytes and output_bytes then
          local rx, tx = tonumber(input_bytes), tonumber(output_bytes)
          network[interface] = { received = rx, sent = tx }
          local previous = previous_network[interface]
          if previous and rx >= previous.received and tx >= previous.sent then
            received = received + rx - previous.received
            sent = sent + tx - previous.sent
            has_network_delta = true
          end
        end
      end
    end
  end

  cpu_percent = idle_percent and 100 - idle_percent or nil
  memory_status = ran and output and format_memory_status(output) or nil
  disk_status = ran and output and format_disk_status(output) or nil
  download_rate = has_network_delta and elapsed > 0 and received / elapsed or nil
  upload_rate = has_network_delta and elapsed > 0 and sent / elapsed or nil
  previous_network = network
  previous_network_time = sampled_at
  show_system_status(window)
end)

return config
