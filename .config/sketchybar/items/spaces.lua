local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

local AEROSPACE = "aerospace"

local spaces = {} -- workspace name -> { item, bracket }
local order = {} -- workspace names in display order
local focused = nil
local apps_by_space = {} -- workspace name -> list of unique app names

local function style_space(name)
	local space = spaces[name]
	if not space then
		return
	end

	local selected = (name == focused)
	local apps = apps_by_space[name] or {}
	local empty = #apps == 0

	local icon_line = ""
	for _, app in ipairs(apps) do
		icon_line = icon_line .. " " .. (app_icons[app] or app_icons["default"])
	end

	-- Empty, unfocused workspaces collapse to a dim number with no background.
	local dim = empty and not selected

	sbar.animate("tanh", 10, function()
		space.item:set({
			icon = {
				highlight = selected,
				color = dim and colors.with_alpha(colors.grey, 0.5) or colors.white,
				padding_right = empty and 7 or 3,
			},
			label = {
				drawing = not empty,
				string = icon_line,
				highlight = selected,
			},
			background = {
				color = dim and colors.transparent or colors.bg1,
				border_color = selected and colors.black or (dim and colors.transparent or colors.bg2),
			},
		})
		space.bracket:set({
			background = {
				border_color = selected and colors.grey or (dim and colors.transparent or colors.bg2),
			},
		})
	end)
end

local function style_all()
	for _, name in ipairs(order) do
		style_space(name)
	end
end

-- One aerospace call for every workspace, instead of one call per workspace.
local function refresh_windows()
	sbar.exec(AEROSPACE .. " list-windows --all --format '%{workspace}|%{app-name}'", function(windows)
		local result = {}
		local seen = {}
		for line in windows:gmatch("[^\r\n]+") do
			local ws, app = line:match("^(.-)|(.*)$")
			if ws and app and app ~= "" then
				result[ws] = result[ws] or {}
				seen[ws] = seen[ws] or {}
				-- Show each app once, even if it has several windows.
				if not seen[ws][app] then
					seen[ws][app] = true
					table.insert(result[ws], app)
				end
			end
		end
		apps_by_space = result
		style_all()
	end)
end

local function refresh_focused(then_fn)
	sbar.exec(AEROSPACE .. " list-workspaces --focused", function(result)
		focused = result:gsub("%s+$", "")
		if then_fn then
			then_fn()
		end
	end)
end

sbar.exec(AEROSPACE .. " list-workspaces --all", function(result)
	local item_order = ""

	for space_name in result:gmatch("[^\r\n]+") do
		local space = sbar.add("item", "space." .. space_name, {
			icon = {
				font = { family = settings.font.numbers },
				string = string.sub(space_name, 3),
				padding_left = 7,
				padding_right = 3,
				color = colors.white,
				highlight_color = colors.red,
			},
			label = {
				padding_right = 12,
				color = colors.grey,
				highlight_color = colors.white,
				font = "sketchybar-app-font:Regular:16.0",
				y_offset = -1,
			},
			padding_right = 1,
			padding_left = 1,
			background = {
				color = colors.bg1,
				border_width = 1,
				height = 26,
				border_color = colors.black,
			},
		})

		local space_bracket = sbar.add("bracket", { space.name }, {
			background = {
				color = colors.transparent,
				border_color = colors.bg2,
				height = 28,
				border_width = 2,
			},
		})

		local space_padding = sbar.add("item", "space.padding." .. space_name, {
			script = "",
			width = settings.group_paddings,
		})

		space:subscribe("mouse.clicked", function()
			sbar.exec(AEROSPACE .. " workspace " .. space_name)
		end)

		spaces[space_name] = { item = space, bracket = space_bracket }
		table.insert(order, space_name)
		item_order = item_order .. " " .. space.name .. " " .. space_padding.name
	end

	sbar.exec("sketchybar --reorder apple " .. item_order .. " front_app")

	-- A single invisible item listens for every event that can change what
	-- the workspaces show.
	local observer = sbar.add("item", "spaces.observer", {
		drawing = false,
		updates = true,
	})

	observer:subscribe("aerospace_workspace_change", function(env)
		if env.FOCUSED_WORKSPACE and env.FOCUSED_WORKSPACE ~= "" then
			focused = env.FOCUSED_WORKSPACE
		end
		refresh_windows()
	end)

	-- Windows opened, closed, moved or focused. macOS can report a closed
	-- window before AeroSpace has dropped it, so refresh again shortly after.
	local pending = false
	observer:subscribe({ "aerospace_windows_change", "space_windows_change", "front_app_switched" }, function()
		refresh_windows()
		if not pending then
			pending = true
			sbar.delay(0.8, function()
				pending = false
				refresh_windows()
			end)
		end
	end)

	observer:subscribe({ "system_woke", "display_change" }, function()
		refresh_focused(refresh_windows)
	end)

	-- Initial state: no need to wait for an event.
	refresh_focused(refresh_windows)
end)
