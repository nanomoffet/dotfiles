-- Microphone mute indicator. Muting sets the system input volume to 0 and
-- remembers the old level so unmuting can restore it.
-- Click to toggle, or bind a key to: sketchybar --trigger mic_toggle
local colors = require("colors")
local settings = require("settings")

local ICON_ON = "󰍬" -- md-microphone
local ICON_OFF = "󰍭" -- md-microphone_off
local SAVE_FILE = os.getenv("HOME") .. "/.cache/sketchybar-mic-volume"

sbar.add("event", "mic_toggle")

local mic = sbar.add("item", "widgets.mic", {
	position = "right",
	update_freq = 5,
	icon = {
		string = ICON_ON,
		font = "Symbols Nerd Font:Regular:16.0",
		color = colors.grey,
		padding_left = 8,
		padding_right = 8,
	},
	label = { drawing = false },
})

local function read_saved()
	local f = io.open(SAVE_FILE, "r")
	if not f then
		return 75
	end
	local v = tonumber(f:read("*l"))
	f:close()
	return (v and v > 0) and v or 75
end

local function write_saved(v)
	os.execute("mkdir -p '" .. os.getenv("HOME") .. "/.cache'")
	local f = io.open(SAVE_FILE, "w")
	if f then
		f:write(tostring(v))
		f:close()
	end
end

local function show(volume)
	if volume == nil then
		-- The input device has no volume control (some USB/Bluetooth mics).
		mic:set({ icon = { string = ICON_ON, color = colors.with_alpha(colors.grey, 0.5) } })
	elseif volume == 0 then
		mic:set({ icon = { string = ICON_OFF, color = colors.red } })
	else
		mic:set({ icon = { string = ICON_ON, color = colors.grey } })
	end
end

local function read_volume(fn)
	sbar.exec("osascript -e 'input volume of (get volume settings)'", function(result)
		fn(tonumber((result or ""):match("%d+")))
	end)
end

local function update()
	read_volume(show)
end

local function toggle()
	read_volume(function(volume)
		if volume == nil then
			return
		end
		local target
		if volume == 0 then
			target = read_saved()
		else
			write_saved(volume)
			target = 0
		end
		sbar.exec("osascript -e 'set volume input volume " .. target .. "'", function()
			show(target)
		end)
	end)
end

mic:subscribe({ "forced", "routine", "system_woke" }, update)
mic:subscribe({ "mouse.clicked", "mic_toggle" }, toggle)

sbar.add("bracket", "widgets.mic.bracket", { mic.name }, {
	background = { color = colors.bg1 },
})

sbar.add("item", "widgets.mic.padding", {
	position = "right",
	width = settings.group_paddings,
})
