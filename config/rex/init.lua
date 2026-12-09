-- Rex config. Edit, then run:
--   rex config check   (validates without applying)
--   rex config reload  (applies it; must run on this Mac, not over a remote connection)
-- A bad rex.* call is skipped with an error; a Lua syntax error keeps the last good config.

-- Splits
rex.bind("cmd+d", "pane.split", { direction = "right" })

-- tmux-style prefix chords work too, if your fingers expect them:
-- rex.bind("ctrl+b>c", "window.new")
