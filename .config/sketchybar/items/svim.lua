-- SketchyVim mode indicator; ~/.config/svim/svim.sh turns it on and off.
local colors = require("colors")
local settings = require("settings")

sbar.add("item", "svim.mode", {
  drawing = false,
  icon = { drawing = false },
  label = {
    color = colors.green,
    font = { style = settings.font.style_map["Black"], size = 12.0 },
  },
})
