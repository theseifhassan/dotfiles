-- Rex config — tmux muscle memory on a Ctrl-b prefix.
-- Reload after editing: rex config reload   (Rex doesn't watch this file)
-- Inspect:              rex keymap

local P = "ctrl+b>"
local function bind(key, action, args) rex.bind(P .. key, action, args) end

-- Ctrl-b Ctrl-b sends a literal Ctrl-b to the program in the pane
bind("ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Windows (tmux) = tabs (Rex)
bind("c",       "client.tab.new")
bind("n",       "client.tab.next")
bind("p",       "client.tab.previous")
bind("shift+6", "client.tab.previous")   -- ^  (last-window; Rex has no MRU tab)
bind(",",       "client.tab.rename")
bind("shift+7", "client.tab.close")      -- &
bind("shift+1", "pane.move_to_new_tab")  -- !  (break-pane)
for i = 1, 9 do                          -- base-index 1
  bind(tostring(i), "client.tab.goto", { index = i })
end

-- Panes
bind("shift+5", "pane.split.right")      -- %
bind("shift+'", "pane.split.down")       -- "
bind("z",       "pane.zoom")
bind("x",       "pane.close")
bind("o",       "pane.focus_next")
bind(";",       "pane.focus_previous")
bind("shift+[", "pane.move.left")        -- {  (swap-pane -U, nearest equivalent)
bind("shift+]", "pane.move.right")       -- }
bind("space",   "pane.balance")
bind("h",       "pane.focus.left")
bind("j",       "pane.focus.down")
bind("k",       "pane.focus.up")
bind("l",       "pane.focus.right")
for _, d in ipairs({ "left", "down", "up", "right" }) do
  bind(d, "pane.focus." .. d)
  bind("alt+" .. d, "pane.resize", { direction = d })
end

-- Sessions
bind("s",       "session.switch")
bind("w",       "session.switch")
bind("shift+4", "session.rename")        -- $
bind("shift+9", "session.previous")      -- (
bind("shift+0", "session.next")          -- )
bind("f",       "pane.go_to_directory")  -- stand-in for tmux-sessionizer

-- Misc
bind("[",       "client.find.open")      -- no vi copy-mode in Rex
bind("shift+;", "client.palette.toggle") -- :  (command prompt)
bind("r",       "client.mode.enter", { name = "pane" })

-- Ctrl-b r: sticky pane mode, stands in for tmux's repeatable (-r) keys.
-- hjkl moves focus, HJKL resizes, = balances; Escape or Enter leaves.
rex.mode("pane", { exclusive = true })
for key, d in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("pane/" .. key,            "pane.focus." .. d)
  rex.bind("pane/shift+" .. key,      "pane.resize", { direction = d })
  rex.bind("pane/" .. d,              "pane.focus." .. d)
  rex.bind("pane/shift+" .. d,        "pane.resize", { direction = d })
end
rex.bind("pane/=",     "pane.balance")
rex.bind("pane/z",     "pane.zoom")
rex.bind("pane/enter", "client.mode.exit")
