-- OVRIN Omarchy 4.6 keybindings.
-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Close window on SUPER+Q only; free SUPER+W for the hidden scratchpad workspace.
hl.unbind("SUPER + W")
o.rebind("SUPER + Q", "Close window", hl.dsp.window.close())

-- Hidden workspace on W: SUPER+W toggles it, SUPER+SHIFT+W moves the focused
-- window there. Frees SUPER+S and replaces Omawrite on SUPER+SHIFT+W.
hl.unbind("SUPER + S")
o.rebind("SUPER + W", "Toggle hidden workspace", hl.dsp.workspace.toggle_special("scratchpad"))
hl.unbind("SUPER + SHIFT + W")
o.rebind(
  "SUPER + SHIFT + W",
  "Move window to hidden workspace",
  hl.dsp.window.move({ workspace = "special:scratchpad", follow = false })
)

-- Region screenshot on SUPER+SHIFT+S.
o.rebind("SUPER + SHIFT + S", "Screenshot region", "omarchy capture screenshot region")

-- File manager: OVRIN patched Nemo (docked Preview Pane Alt+P, Tab/Shift+Tab rename).
o.rebind("SUPER + X", "File manager", { omarchy = "files" })
o.rebind("SUPER + SHIFT + F", "File manager", { omarchy = "files" })
o.rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { omarchy = "files-cwd" })

-- Browser hierarchy: Firefox default (SUPER+SHIFT+B), Ladybird secondary
-- (SUPER+SHIFT+CTRL+B), Chrome/Chromium optional dev-only.
o.rebind("SUPER + SHIFT + CTRL + B", "Browser (Ladybird)", "omarchy-launch-secondary-browser")

-- Zed editor.
o.rebind("SUPER + Z", "Zed editor", { launch = "zeditor" })

-- Voxtype push-to-talk dictation and long-form meeting recording toggle.
o.rebind("SUPER + H", "Voxtype push-to-talk", "voxtype record toggle")
o.rebind("SUPER + SHIFT + H", "Voxtype meeting toggle", "voxtype-meeting-toggle")

-- Curated Quickshell plugins (OmaWhatsApp, Snitch, Skill Manager).
o.rebind("SUPER + SHIFT + ALT + G", "OmaWhatsApp", "omarchy-shell io.github.moizibnyousaf.omawhatsapp toggleApp '{}'")
o.rebind("SUPER + SHIFT + ALT + S", "Snitch", "omarchy-shell shell toggle io.github.chris.snitch '{}'")
o.rebind("SUPER + SHIFT + K", "Skill Manager", "omarchy-shell shell summon firstpick.skill-manager '{}'")

-- OVRIN suite launchers (gracefully notify if a tool is not installed on this machine).
o.rebind("SUPER + A", "Soliton Action Center", "ovrin-launch-tool soliton")
o.rebind("SUPER + U", "Soliton Quick Note", "ovrin-launch-tool soliton-quick-note")
o.rebind("SUPER + SHIFT + CTRL + Q", "QREAM", "ovrin-launch-tool qream-up")

-- Coding agents: institutional home workspace for Codex / default agent & Claude Code.
o.rebind("SUPER + SHIFT + CTRL + A", "Agent", "ovrin-agent --pick")
o.rebind("SUPER + SHIFT + CTRL + S", "Claude Code", "ovrin-agent-claude --pick")

-- Optional workstation gaming launcher (only bound when installed).
if o.cmd_present("lutris") then
  o.rebind("SUPER + SHIFT + L", "Lutris", { launch = "lutris" })
end
