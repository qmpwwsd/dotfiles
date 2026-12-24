-- From qmpwwsd/nixos shared/yazi/init.lua. Plugins: package.toml (ya pkg install).
require("full-border"):setup()
require("git"):setup()
require("bookmarks"):setup({ persist = "all", desc_format = "parent" })
require("relative-motions"):setup({ show_numbers = "relative", show_motion = true })

-- Keep zoxide's database in sync with directories visited in yazi
require("zoxide"):setup({ update_db = true })

-- Status bar: show the hovered file's modification time and owner
Status:children_add(function()
	local h = cx.active.current.hovered
	if not h or not h.cha.mtime then
		return ""
	end
	return ui.Line({ ui.Span(os.date("%Y-%m-%d %H:%M ", h.cha.mtime // 1)):fg("blue") })
end, 500, Status.RIGHT)
