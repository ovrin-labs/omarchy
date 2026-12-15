# OVRIN Omarchy 4.6 Fork (`ovrin-labs/omarchy`)

Fork of upstream [`omacom/omarchy`](https://github.com/omacom/omarchy) starting from **`v4.6.1`** (branch `ovrin`), baking the complete OVRIN desktop environment, patched file manager, browser hierarchy, Quickshell bar/plugin ecosystem, Hyprland window tiling/snapping, branding, and **Microsoft Surface Laptop 4 (AMD)** hardware fixes into one clean, reproducible tree.

First proof target: **Microsoft Surface Laptop 4 (AMD, 8 GiB RAM, 2256×1504 HiDPI)** — desktop workstation adoption follows after the laptop run is verified end-to-end.

---

## Complete Inventory of Baked-In Customizations

### 1. Package Curation & De-bloat
- **`install/omarchy-base.packages`**:
  - **Replaced** `google-chrome` → `firefox` + `ladybird-bin`.
  - **Replaced** `folio` → `nemo`, `nemo-fileroller`, `file-roller`, `poppler-glib`, `libarchive`, `p7zip`, `libgsf`, `yaru-icon-theme`.
  - **Added** `zed`, `alacritty`, `sqlite`, `rust`.
  - **Removed bloat**: `cliamp`, `fantasi`, `flowtunes`, `hype`, `monologue`, `omacalc`, `omacut`, `omawrite`, `omarchy-themes-intros`, `omarchy-themes-loops`, `plain`, `signed`, `superwhisper-bin`, and CJK `fcitx5-*` addons (remain opt-in via Setup → Region).
- **`default/regions/global/applications`** & **`default/hypr/bindings/regions/global.lua`**:
  - Stripped consumer/37signals/Google/social webapp launchers and hotkeys (`Basecamp`, `HEY`, `Google Contacts/Maps/Messages/Photos`, `Game Vibes`, `ChatGPT`, `Grok`, `Discord`, `Netflix`, `Spotify`, `WhatsApp Web`, `X`, `YouTube`, `Zoom`).

### 2. Browser Hierarchy (Firefox Default → Ladybird Secondary → Chrome Dev-Only)
- **Firefox (Daily Driver)**:
  - Default `x-scheme-handler/http` and `x-scheme-handler/https` in `default/applications/mimeapps.list`.
  - `default/firefox/policies.json` automatically deploys Mozilla's **Multi-Account Containers** (`@testpilot-containers`), enables container UI + left-click `+` container picker (`privacy.userContext.newTabContainerOnLeftClick.enabled`), always-on Bookmarks Toolbar, CSV login import, VAAPI hardware decode, fractional scaling, and XDG portal file picker.
  - `install/user/firefox.sh` sets `MOZ_ENABLE_WAYLAND=1`.
  - `install/config/browser-policy.sh` deploys `/usr/lib/firefox/distribution/policies.json`.
- **Ladybird (Secondary Fallback)**:
  - `SUPER + SHIFT + CTRL + B` via `bin/omarchy-launch-secondary-browser`.
  - Named & ephemeral profile CLI helper: `bin/ovrin-ladybird-profile <profile|temp|--list>`.
- **Chrome / Chromium (Dev-Only)**:
  - Excluded from base packages; `install/user/chromium.sh` is safely guarded when Chrome/Chromium is not installed.

### 3. Patched Nemo 6.6.4 File Manager (Replaces `folio`)
- **`ovrin/nemo/ovrin-nemo-6.6.4.patch`** + **`ovrin/nemo/PKGBUILD`** + **`bin/ovrin-build-nemo`**:
  - **Native docked right-side Preview Pane** (`Alt+P`, View → Preview Pane): images (with `glycin` fallback), PDFs with page navigation (`poppler-glib`), Office docs (`gsf-office-thumbnailer`), videos (`ffmpegthumbnailer`), text/code/markdown, and read-only `libarchive` listings for `.zip`, `.7z`, `.rar`, `.tar.*`, and ZIP-subclass packages.
  - **`Tab` / `Shift+Tab` sequential inline rename** in list view.
  - **Exact MIME Type display & Type sorting/grouping** (`get_description(file, TRUE)` so `.zip`, `.rar`, `.7z`, etc. never collapse into a generic `"Archive"` bucket).
- **Wired across the OS**:
  - `bin/omarchy-launch-files`, `bin/omarchy-launch-files-cwd`, `bin/omarchy-theme-bg-install`, `bin/omarchy-install-gaming-retroarch`, `shell/plugins/panels/dropbox/Service.qml` all route to Nemo (preferring `~/.local/bin/nemo`).
  - `config/xdg-desktop-portal/hyprland-portals.conf` uses `org.freedesktop.impl.portal.FileChooser=gtk` (removing `folio`).
  - `default/hypr/windows.lua` adds `nemo` transparency opt-in.
  - `default/nemo/actions/ovrin-toggle-hidden.nemo_action` + `bin/nemo-toggle-hidden` adds right-click **Hide / Unhide (`.hidden`)**.
  - `ovrin-build-nemo` raises `org.nemo.preferences thumbnail-limit` to `104857600` (100 MB) and binds archive MIME types to `org.gnome.FileRoller.desktop` for safe read-only inspection.

### 4. Theme, Icons, Branding, Screensaver & Native Quickshell Patches
- **First-class `themes/ovrin/` theme** (set as default in `default/regions/global/theme`):
  - Obsidian/gold palette (`#121214` bg, `#d9a93c` gold accent, `#33301f` selection, `#e3e1dc` fg), boot/login/shutdown splash colors, `shell.lock.toml`, `keyboard.rgb`, `unlock.png`, `preview.png`, and 4 optimized 4K WebP OVRIN wallpapers (`themes/ovrin/backgrounds/ovrin-1..4.webp`).
  - `icons.theme` = `Yaru-blue`, preserved across theme switches by updated `bin/omarchy-theme-set-gnome` and `bin/omarchy-theme-set-qt`.
- **OVRIN Branding & Screensaver**:
  - `logo.txt` ships the OVRIN ASCII wordmark for screensaver & reset defaults.
  - `bin/ovrin-screensaver` preserves the curated gold/black/silver/stone `ttfx` effect pool (`burn sweep crumble waves swarm thunderstorm randomsequence blackhole`).
- **Native Omarchy 4.6 Quickshell Patches** (no stale 4.0.3 clones):
  - `shell/plugins/polkit/PolkitAgent.qml`: plays `/usr/share/sounds/freedesktop/stereo/bell.oga` via `pw-play` whenever a Polkit or encrypted-drive unlock prompt opens.
  - `shell/plugins/notifications/Toast.qml`: keeps the top-right `✕` dismiss button gently visible and immediately clickable without width-shifting toasts on hover.
- **Top Bar, Dock, Menu & Curated Plugins**:
  - `config/omarchy/shell.json`: 4.6.1 5-section bar layout (`opaque` background), relaxed idle timers (`screensaver: 600`, `lock: 1200`), and clean OVRIN dock (`visibility: "first-app"`, pinned to `nemo`, `omarchy-browser`, `omarchy-terminal`, `omarchy-agent`, `dev.zed.Zed`, `obsidian`).
  - `config/omarchy/extensions/omarchy-menu.jsonc`: ThemeBook integration on `appearance.theme` with stock picker fallback + `OVRIN` submenu.
  - Bundled plugins under `ovrin/plugins/`:
    - `ovrin.menu-button`: Soliton cutout bar launcher (left-click Soliton / menu fallback, middle-click Omarchy menu, right-click terminal).
    - `ovrin.plugin-manager`: Upgraded to all 5 Omarchy 4.6 bar sections (`left`, `centerBegin`, `center`, `centerEnd`, `right`).
  - `ovrin/plugins.json` + `bin/ovrin-sync-plugins`: installs and places all 12 vetted community plugins (`news`, `radio-atlas`, `omawhatsapp`, `youtube-suggester`, `system-monitor`, `snitch`, `notification-center`, `omamail`, `quattro4x4`, `ytdlp`, `skill-manager`, `themebook`) with profile filtering (excluding workstation-only OpenRGB on `surface-laptop-4`).

### 5. Hyprland Window Tiling, Edge Snapping, Input & Keybindings
- **`config/hypr/looknfeel.lua`** + **`config/hypr/snap_resize.lua`** + **`bin/hypr-snap-resize`**:
  - `resize_on_border = true`, `extend_border_grab_area = 15`.
  - Dragged tiled window edges snap cleanly to quarters, thirds, and half (`0.25, 1/3, 0.5, 2/3, 0.75`) without floating windows.
- **`config/hypr/input.lua`**: `kb_options = ""` (normal Caps Lock) + Surface Laptop 4 touchpad ergonomics (`clickfinger_behavior = true`, `scroll_factor = 0.4`, `disable_while_typing = true`).
- **`config/hypr/hyprland.lua`**: `ovrin-agent` silent background rule on workspace `7 silent` with `no_initial_focus = true`.
- **`config/hypr/bindings.lua`**:
  - `SUPER + Q` Close window (`SUPER + W` unbound from close)
  - `SUPER + W` Toggle hidden workspace (`special:scratchpad`), `SUPER + SHIFT + W` Move window to hidden workspace
  - `SUPER + SHIFT + S` Region screenshot
  - `SUPER + X` / `SUPER + SHIFT + F` Patched Nemo; `SUPER + ALT + SHIFT + F` Patched Nemo in terminal CWD
  - `SUPER + SHIFT + B` Firefox; `SUPER + SHIFT + CTRL + B` Ladybird
  - `SUPER + Z` Zed editor
  - `SUPER + H` Voxtype push-to-talk; `SUPER + SHIFT + H` Voxtype meeting toggle
  - `SUPER + A` Soliton Action Center; `SUPER + U` Soliton Quick Note; `SUPER + SHIFT + CTRL + Q` QREAM
  - `SUPER + SHIFT + CTRL + A` Default agent (`ovrin-agent`); `SUPER + SHIFT + CTRL + S` Claude Code (`ovrin-agent-claude`)
  - `SUPER + SHIFT + ALT + G` OmaWhatsApp; `SUPER + SHIFT + ALT + S` Snitch; `SUPER + SHIFT + K` Skill Manager
  - `SUPER + SHIFT + L` Lutris (bound only when `lutris` is installed)

### 6. Terminals, Editor, Prompt, Dictation & Institutional Namespace
- **`config/alacritty/alacritty.toml`** & **`config/foot/foot.ini`**: JetBrainsMono Nerd Font 9 pt, 14 px padding, CSI-u `Shift+Return` / `Alt+Shift+Return` bindings, OSC52 CopyPaste.
- **`config/zed/settings.json`**: existing-window CLI open, UI 16 / buffer 15, system dark/light theme.
- **`config/starship.toml`**: crisp cyan `❯`/`✗` prompt with 2-level directory truncation and git status.
- **`default/voxtype/config.toml`** + **`bin/voxtype-meeting-toggle`** + **`bin/voxtype-note-inspector`**: meeting mode enabled (30 s chunks, retained PipeWire `audio.wav`), atomic paste output, Quickshell OSD, CPU-friendly `base.en` laptop default (models are never auto-downloaded).
- **`bin/ovrin-namespace-init`**: creates the 9 core numbered OVRIN directories (`00_constitution` .. `90_archive`) plus `Work` and `Pictures/screenshots`, applies `Yaru-yellow` custom folder icons **only** to those 9 core directories (leaving every other folder standard `Yaru-blue`), and writes `$HOME`-relative `environment.d/` and `uwsm/env.d/` drop-ins.

### 7. Microsoft Surface Laptop 4 (AMD) Hardware Fixes & Profiles
- **`install/hardware/fix-surface-keyboard.sh`** (fixes upstream 4.6.1 bug):
  - No longer aborts when `lsmod | grep pinctrl_` is empty (`pinctrl_amd` is compiled into the Arch kernel).
  - Appends via **`MODULES+=(...)`** in `/etc/mkinitcpio.conf.d/95-surface-sam-input.conf` (preserving earlier Omarchy initramfs drop-ins) and omits Intel-only `intel_lpss_pci` on AMD CPUs:
    `8250_dw surface_aggregator surface_aggregator_registry surface_aggregator_hub surface_hid_core surface_hid surface_kbd`.
- **`install/hardware/microsoft/surface-laptop-4-amd.sh`**:
  - Queues `vulkan-radeon` for Radeon Vega iGPU, pairs with upstream `install/hardware/low-memory.sh` (full-RAM zstd zram + `vm.swappiness=100` on 8 GiB RAM), and records hardware notes (AMD HID-over-SPI touchscreen `MSHW0231`/`045E:0C19` — do not install Intel `iptsd`).
- **Profiles**: `ovrin/profiles/surface-laptop-4.conf` and `ovrin/profiles/workstation-rig.conf`, applied via `bin/ovrin-bootstrap`.

### 8. Core OVRIN Software Stack (`ovrin/stack.json` + `bin/ovrin-install-stack`)
- Automatically wired into `bin/ovrin-bootstrap` (skippable with `--skip-stack`, or runnable standalone via `ovrin-install-stack [--only <ids>]`):
  - **Soliton** (`ovrin-labs/soliton`) → `~/.local/bin/soliton`
  - **QROC** (`ovrin-labs/qroc`) → `~/.local/bin/qroc-intake`, `~/.local/bin/qroc-run`
  - **QREAM** (`ovrin-labs/qream`) → `~/.local/bin/qream`, `~/.local/bin/qream-install`
  - **Lorengine** (`ovrin-labs/lorengine`) → `~/.local/bin/lorengine`, `~/.local/bin/lorengd`, `~/.local/bin/lorengine-tui`
  - **Zeno** (`ovrin-labs/codex`, branch `ovrin`) → `~/.local/bin/zeno`, `~/.local/bin/zeno-codex`, `~/.local/bin/ovrin-codex` (also preferred by `bin/ovrin-agent` on `SUPER+SHIFT+CTRL+A`).
- Cargo build parallelism automatically throttles to `--jobs 2` on machines with ≤ 10 GiB RAM (such as the 8 GiB Surface Laptop 4) to prevent OOM kills during release builds.
- Zetl and Zerde are intentionally deferred from the default stack manifest for rapid laptop readiness.

---

## Deploying to Microsoft Surface Laptop 4 (AMD)

### Option A: Fresh Omarchy 4.6 Install → Link & Bootstrap OVRIN Fork
1. Install stock Omarchy 4.6 onto the Surface Laptop 4 (use a USB keyboard during initial LUKS unlock if installing from the stock upstream ISO before applying this fork's initramfs fix).
2. Clone this fork and point Omarchy at it:
   ```bash
   git clone -b ovrin https://github.com/ovrin-labs/omarchy.git ~/Work/ovrin-omarchy
   ~/Work/ovrin-omarchy/bin/omarchy-dev-link ~/Work/ovrin-omarchy --no-reboot
   ```
3. Install any packages from `install/omarchy-base.packages` not yet on disk (e.g. `firefox`, `ladybird-bin`, `nemo`, `nemo-fileroller`, `file-roller`, `poppler-glib`, `libarchive`, `p7zip`, `libgsf`, `yaru-icon-theme`, `zed`, `alacritty`, `sqlite`, `meson`, `ninja`, `glib2-devel`, `intltool`).
4. Run the idempotent OVRIN bootstrap for Surface Laptop 4:
   ```bash
   OMARCHY_PATH=~/Work/ovrin-omarchy ~/Work/ovrin-omarchy/bin/ovrin-bootstrap --profile surface-laptop-4 --yes
   ```
5. Reboot so `/etc/omarchy.conf`, `95-surface-sam-input.conf` UKIs, and session env drop-ins activate cleanly.

### Surface Laptop 4 Verification Checklist
- [ ] **Early LUKS Unlock**: Built-in Surface keyboard types passphrase at boot with NO external USB keyboard attached.
- [ ] **Memory & Display**: `zramctl` shows ~8 GiB `zstd` zram; `2256x1504` display renders sharp fractional scaling; touchpad clickfinger + edge resize works.
- [ ] **OVRIN Theme & Branding**: Dark obsidian/gold palette, `Yaru-blue` icon theme, OVRIN wallpaper, OVRIN ASCII screensaver, Polkit prompt plays bell ding.
- [ ] **Patched Nemo (`SUPER+X` / `SUPER+SHIFT+F`)**: `Alt+P` opens docked Preview Pane (images, PDFs, text, archives); `Tab` / `Shift+Tab` renames sequentially; Type column displays & groups exact MIME types; right-click `.hidden` toggle works; **only** the 9 numbered canon directories have yellow folders.
- [ ] **Browser Hierarchy**: `SUPER+SHIFT+B` opens Firefox with Multi-Account Containers enabled + left-click `+` container picker; `SUPER+SHIFT+CTRL+B` opens Ladybird.
- [ ] **Tiling & Keybindings**: Dragging a tiled edge snaps to quarters/thirds/half without floating; `SUPER+Q` closes; `SUPER+W` / `SUPER+SHIFT+W` controls hidden workspace; `SUPER+SHIFT+S` takes region screenshot; `SUPER+Z` opens Zed.
- [ ] **Quickshell Bar & Plugins**: Opaque top bar with Soliton launcher button, Plugin Manager (all 5 sections), notification `✕` close button, and synced community widgets (no desktop-only RGB widget).

---

## Tracking Upstream Omarchy Releases

```bash
git fetch upstream --tags
git checkout ovrin
git merge v4.6.2   # or rebase onto latest upstream tag
./test/cli
./test/shell.d/ovrin-fork-test.sh
```
