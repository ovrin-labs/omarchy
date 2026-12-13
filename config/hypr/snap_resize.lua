-- Snap a dragged tiled-window edge to the next grid line in the drag direction
-- (quarters, thirds, half of the monitor); the neighbouring tiles re-tile around it.
-- On press: remember the tiled geometry of the workspace under the cursor.
-- On release: if a tiled edge moved, hypr-snap-resize snaps it.
-- Plain clicks start nothing. Remove the require line in looknfeel.lua to turn it off.
SnapResize = SnapResize or {}

local function tiled(ws)
  local out = {}
  if not ws then return out end
  for _, w in ipairs(hl.get_workspace_windows(ws)) do
    if not w.floating and w.mapped and not w.hidden and w.fullscreen == 0 then
      out[#out + 1] = { address = w.address, x = w.at.x, y = w.at.y, w = w.size.x, h = w.size.y }
    end
  end
  return out
end

local function workspace_under_cursor(ws_override)
  if ws_override then return hl.get_workspace(ws_override) end
  local m = hl.get_monitor_at_cursor()
  return m and hl.get_active_workspace(m) or nil
end

function SnapResize.press(ws_override)
  local ws = workspace_under_cursor(ws_override)
  SnapResize.before = tiled(ws)
  SnapResize.ws = ws and ws.id or nil
end

function SnapResize.release(ws_override)
  local before = SnapResize.before
  SnapResize.before = nil
  if not before or #before < 2 then return end
  local ws = ws_override and hl.get_workspace(ws_override) or (SnapResize.ws and hl.get_workspace(SnapResize.ws))
  local now = tiled(ws)
  if #now ~= #before then return end
  local seen, changed = {}, false
  for _, g in ipairs(now) do seen[g.address] = g end
  for _, b in ipairs(before) do
    local g = seen[b.address]
    if not g then return end
    if g.w ~= b.w or g.h ~= b.h then changed = true end
  end
  if not changed then return end
  local parts = {}
  for _, b in ipairs(before) do
    parts[#parts + 1] = string.format('{"address":"%s","x":%d,"y":%d,"w":%d,"h":%d}', b.address, b.x, b.y, b.w, b.h)
  end
  hl.exec_cmd("hypr-snap-resize '[" .. table.concat(parts, ",") .. "]'")
end

hl.bind("mouse:272", function() SnapResize.press() end, { non_consuming = true, description = "Remember tiled sizes for edge snapping" })
hl.bind("mouse:272", function() SnapResize.release() end, { release = true, non_consuming = true, description = "Snap a dragged tiled edge" })
