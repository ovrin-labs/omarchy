-- OVRIN Hyprland look'n'feel overrides.

-- Drag the edge of any tiled window to resize it; neighbouring tiles adjust and
-- stay tiled. Extended 15 px grab area beyond the border makes edge drags
-- effortless on both desktop displays and laptop touchpads.
hl.config({
  general = {
    resize_on_border = true,
    extend_border_grab_area = 15,
  },
})

-- Snap dragged tiled edges to quarters, thirds, and half of the monitor.
require("hypr.snap_resize")
