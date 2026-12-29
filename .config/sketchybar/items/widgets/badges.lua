-- Dock-badge counts for chat and mail apps, read with `lsappinfo`.
-- Grey icon: app not running. White: running, nothing new.
-- Yellow: unread dot. Red: a count.
local colors = require("colors")
local settings = require("settings")

-- Right-positioned items are laid out right to left.
local apps = {
	{ name = "Mail", icon = ":mail:" },
	{ name = "Microsoft Teams", icon = ":microsoft_teams:" },
	{ name = "Slack", icon = ":slack:" },
}

local items = {}
local names = {}

for i, app in ipairs(apps) do
	local item = sbar.add("item", "widgets.badge." .. i, {
		position = "right",
		icon = {
			string = app.icon,
			font = "sketchybar-app-font:Regular:16.0",
			color = colors.grey,
			padding_left = 6,
			padding_right = 6,
			y_offset = -1,
		},
		label = {
			drawing = false,
			padding_left = 0,
			padding_right = 6,
			font = { family = settings.font.numbers, style = settings.font.style_map["Bold"] },
		},
	})

	item:subscribe("mouse.clicked", function()
		sbar.exec("open -a '" .. app.name .. "'")
	end)

	items[i] = item
	table.insert(names, item.name)
end

local function apply(item, output)
	-- Empty output: the app is not running.
	if output:match("^%s*$") then
		item:set({ icon = { color = colors.with_alpha(colors.grey, 0.6) }, label = { drawing = false } })
		return
	end

	local badge = output:match('"label"="([^"]*)"') or ""
	local color = colors.white
	if badge:match("^%d+$") then
		color = colors.red
	elseif badge == "•" then
		color = colors.yellow
	elseif badge ~= "" then
		color = colors.orange
	end

	item:set({
		icon = { color = color },
		label = {
			drawing = badge ~= "" and badge ~= "•",
			string = badge,
			color = color,
		},
	})
end

-- One shell call per update for all apps, split on a marker.
local cmd = ""
for _, app in ipairs(apps) do
	cmd = cmd .. "lsappinfo info -only StatusLabel '" .. app.name .. "'; echo '@@BADGE@@'; "
end

local function update()
	sbar.exec(cmd, function(output)
		local i = 1
		for chunk in (output .. "\n"):gmatch("(.-)@@BADGE@@\n?") do
			if items[i] then
				apply(items[i], chunk)
			end
			i = i + 1
		end
	end)
end

-- The first item drives updates for all of them.
items[1]:set({ update_freq = 15 })
items[1]:subscribe({ "forced", "routine", "front_app_switched", "system_woke" }, update)

sbar.add("bracket", "widgets.badges.bracket", names, {
	background = { color = colors.bg1 },
})

sbar.add("item", "widgets.badges.padding", {
	position = "right",
	width = settings.group_paddings,
})
