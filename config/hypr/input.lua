-- OVRIN Hyprland input overrides.

-- Standard Caps Lock (no shift+caps compose surprise) and responsive touchpad
-- defaults suitable for Surface Laptop 4 and desktop workstations alike.
hl.config({
  input = {
    kb_options = "",

    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
      scroll_factor = 0.4,
      disable_while_typing = true,
    },
  },
})
