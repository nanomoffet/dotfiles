-- Next meeting today, read with icalBuddy (brew install ical-buddy).
-- Hidden when there are no more timed events today.
-- Left click: join the meeting link if the event has one, else open Calendar.
-- Right click: open Calendar.
local colors = require("colors")
local settings = require("settings")

local ICALBUDDY = "/opt/homebrew/bin/icalBuddy"
local ICON_CAL = "󰃰" -- md-calendar_clock
local ICON_VIDEO = "󰕧" -- md-video

local meeting = sbar.add("item", "meeting", {
	position = "right",
	drawing = false,
	update_freq = 60,
	padding_left = settings.group_paddings,
	padding_right = 0,
	icon = {
		string = ICON_CAL,
		font = "Symbols Nerd Font:Regular:15.0",
		padding_left = 8,
	},
	label = {
		max_chars = 28,
		padding_right = 8,
		font = { style = settings.font.style_map["Semibold"], size = 12.0 },
	},
	background = {
		color = colors.bg1,
		border_color = colors.bg2,
	},
})

local current_link = nil

-- Hosts of video-call links worth joining directly.
local link_hosts = {
	"teams%.microsoft%.com",
	"teams%.live%.com",
	"zoom%.us",
	"meet%.google%.com",
	"webex%.com",
	"gotomeeting%.com",
	"whereby%.com",
	"facetime%.apple%.com",
}

local function find_link(text)
	for url in text:gmatch("https?://[^%s<>\"'%)%]]+") do
		for _, host in ipairs(link_hosts) do
			if url:match("^https?://[^/]*" .. host) then
				return url
			end
		end
	end
	return nil
end

-- Parses "2026-12-29 at 09:00 - 10:00" or
-- "2026-12-29 at 23:00 - 2026-12-30 at 01:00" into start and end times.
local function parse_times(datetime)
	local y, m, d, sh, sm = datetime:match("(%d+)-(%d+)-(%d+) at (%d+):(%d+)")
	if not y then
		return nil
	end
	local start = os.time({ year = y, month = m, day = d, hour = sh, min = sm })

	local rest = datetime:match("%-%s*(.*)$") or ""
	local ey, em, ed = rest:match("(%d+)-(%d+)-(%d+)")
	local eh, emin = rest:match("(%d+):(%d+)%s*$")
	local finish = start
	if eh then
		finish = os.time({
			year = ey or y,
			month = em or m,
			day = ed or d,
			hour = eh,
			min = emin,
		})
	end
	return start, finish
end

local cmd = ICALBUDDY
	.. " -n -ea -nc -nrd -b '@@EVT@@' -ps '|~|'"
	.. " -po 'datetime,title,location,url,notes'"
	.. " -iep 'datetime,title,location,url,notes'"
	.. " -df '%Y-%m-%d' -tf '%H:%M' -li 5 eventsToday 2>/dev/null"

local function update()
	sbar.exec(cmd, function(output)
		local now = os.time()
		local found = nil

		-- Split on the event marker (notes may contain "@", so no [^@] patterns).
		local chunks = {}
		local text = output or ""
		local pos = text:find("@@EVT@@", 1, true)
		while pos do
			local next_pos = text:find("@@EVT@@", pos + 7, true)
			table.insert(chunks, text:sub(pos + 7, (next_pos or 0) - 1))
			pos = next_pos
		end

		for _, chunk in ipairs(chunks) do
			local fields = {}
			for field in chunk:gmatch("[^~]+") do
				table.insert(fields, field)
			end
			local start, finish = parse_times(fields[1] or "")
			if start and finish > now then
				found = {
					title = (fields[2] or "Event"):gsub("%s+$", ""),
					start = start,
					finish = finish,
					link = find_link(chunk),
				}
				break
			end
		end

		if not found then
			current_link = nil
			meeting:set({ drawing = false })
			return
		end

		current_link = found.link
		local mins = math.floor((found.start - now) / 60)
		local when, color
		if mins <= 0 then
			when, color = "now", colors.green
		elseif mins <= 5 then
			when, color = "in " .. mins .. "m", colors.red
		elseif mins <= 60 then
			when, color = "in " .. mins .. "m", colors.yellow
		else
			when, color = os.date("%H:%M", found.start), colors.white
		end

		meeting:set({
			drawing = true,
			icon = {
				string = found.link and ICON_VIDEO or ICON_CAL,
				color = color,
			},
			label = { string = found.title .. " · " .. when },
		})
	end)
end

meeting:subscribe({ "forced", "routine", "system_woke" }, update)

meeting:subscribe("mouse.clicked", function(env)
	if env.BUTTON ~= "right" and current_link then
		sbar.exec("open '" .. current_link:gsub("'", "%%27") .. "'")
	else
		sbar.exec("open -a Calendar")
	end
end)
