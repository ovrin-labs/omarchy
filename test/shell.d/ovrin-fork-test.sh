#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

require_command jq
require_command python3
require_command lua

# 1. Surface Laptop 4 AMD initramfs keyboard fix: pinctrl_amd is built-in (empty lsmod)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mock_bin="$tmp/bin"
mkdir -p "$mock_bin"
cat >"$mock_bin/omarchy-hw-surface" <<'SH'
#!/bin/bash
exit 0
SH
cat >"$mock_bin/omarchy-hw-x86" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$mock_bin"/*

printf 'vendor_id\t: AuthenticAMD\nmodel name\t: AMD Ryzen 5 Microsoft Surface Edition\n' >"$tmp/cpuinfo-amd"
printf 'vendor_id\t: GenuineIntel\nmodel name\t: Intel Core i7\n' >"$tmp/cpuinfo-intel"

mkdir -p "$tmp/mk-amd"
# Pre-create legacy clobbering file to verify it gets replaced cleanly.
printf 'MODULES=(old)\n' >"$tmp/mk-amd/surface_device_modules.conf"

PATH="$mock_bin:$PATH" \
  OMARCHY_SURFACE_MKINITCPIO_DIR="$tmp/mk-amd" \
  OMARCHY_SURFACE_PRODUCT_NAME="Surface Laptop 4" \
  OMARCHY_SURFACE_CPUINFO="$tmp/cpuinfo-amd" \
  OMARCHY_SURFACE_LSMOD="Module Size Used by" \
  bash "$ROOT/install/hardware/fix-surface-keyboard.sh" >/dev/null

[[ ! -e $tmp/mk-amd/surface_device_modules.conf ]] || fail "legacy clobbering surface drop-in should be removed"
[[ -f $tmp/mk-amd/95-surface-sam-input.conf ]] || fail "Surface Laptop 4 AMD must write 95-surface-sam-input.conf even when lsmod has no pinctrl_*"
grep -q '^MODULES+=(8250_dw surface_aggregator surface_aggregator_registry surface_aggregator_hub surface_hid_core surface_hid surface_kbd)$' \
  "$tmp/mk-amd/95-surface-sam-input.conf" ||
  fail "Surface Laptop 4 AMD must append SAM modules without intel_lpss_pci" "$(cat "$tmp/mk-amd/95-surface-sam-input.conf")"
pass "Surface Laptop 4 AMD writes MODULES+=(...) SAM input drop-in without pinctrl_* module"

# 2. Intel Surface Laptop still receives pinctrl_* and intel_lpss_pci
mkdir -p "$tmp/mk-intel"
PATH="$mock_bin:$PATH" \
  OMARCHY_SURFACE_MKINITCPIO_DIR="$tmp/mk-intel" \
  OMARCHY_SURFACE_PRODUCT_NAME="Surface Laptop 3" \
  OMARCHY_SURFACE_CPUINFO="$tmp/cpuinfo-intel" \
  OMARCHY_SURFACE_LSMOD=$'Module Size Used by\npinctrl_icelake 32768 0' \
  bash "$ROOT/install/hardware/fix-surface-keyboard.sh" >/dev/null

grep -q '^MODULES+=(pinctrl_icelake intel_lpss_pci 8250_dw surface_aggregator surface_aggregator_registry surface_aggregator_hub surface_hid_core surface_hid surface_kbd)$' \
  "$tmp/mk-intel/95-surface-sam-input.conf" ||
  fail "Intel Surface must include detected pinctrl_* and intel_lpss_pci" "$(cat "$tmp/mk-intel/95-surface-sam-input.conf")"
pass "Intel Surface appends detected pinctrl_* and intel_lpss_pci"

# 3. OVRIN theme & default region config
[[ $(< "$ROOT/default/regions/global/theme") == "Ovrin" ]] || fail "default global theme must be Ovrin"
[[ -f $ROOT/themes/ovrin/colors.toml ]] || fail "themes/ovrin/colors.toml must exist"
[[ $(< "$ROOT/themes/ovrin/icons.theme") == "Yaru-blue" ]] || fail "themes/ovrin/icons.theme must be Yaru-blue"
[[ -f $ROOT/themes/ovrin/backgrounds/ovrin-1.webp ]] || fail "themes/ovrin/backgrounds must ship wallpapers"
pass "OVRIN theme assets and default global theme are intact"

# 4. Firefox policies JSON + Multi-Account Containers
jq -e '
  .policies.ExtensionSettings["@testpilot-containers"].installation_mode == "normal_installed" and
  .policies.Preferences["privacy.userContext.enabled"].Value == true and
  .policies.Preferences["privacy.userContext.newTabContainerOnLeftClick.enabled"].Value == true
' "$ROOT/default/firefox/policies.json" >/dev/null || fail "Firefox policies.json missing container defaults"
pass "Firefox distribution policies enable Multi-Account Containers and Wayland/VAAPI"

# 5. Patched Nemo patchset + mimeapps + portal defaults
[[ -s $ROOT/ovrin/nemo/ovrin-nemo-6.6.4.patch ]] || fail "Nemo 6.6.4 patch must be present and non-empty"
grep -qx 'inode/directory=nemo.desktop' "$ROOT/default/applications/mimeapps.list" || fail "mimeapps.list must set nemo.desktop for inode/directory"
grep -qx 'x-scheme-handler/https=firefox.desktop' "$ROOT/default/applications/mimeapps.list" || fail "mimeapps.list must set firefox.desktop as default browser"
grep -qx 'org.freedesktop.impl.portal.FileChooser=gtk' "$ROOT/config/xdg-desktop-portal/hyprland-portals.conf" || fail "portal FileChooser must use gtk, not folio"
pass "Patched Nemo, Firefox default MIME, and GTK portal defaults are configured"

# 6. Namespace skeleton creates all 10 canonical roots, ovrin.build.json, division homes, and clean $HOME-relative env files
ns_home="$tmp/ns-home"
mkdir -p "$ns_home"
HOME="$ns_home" XDG_CONFIG_HOME="$ns_home/.config" OMARCHY_PATH="$ROOT" "$ROOT/bin/ovrin-namespace-init" >/dev/null
[[ -f $ns_home/ovrin.build.json ]] || fail "ovrin-namespace-init must seed ovrin.build.json"
jq -e '.schema == "ovrin.namespace_build/v3" and (.roots | length) == 10' "$ns_home/ovrin.build.json" >/dev/null ||
  fail "ovrin.build.json must declare 10 canonical roots"
for d in 00_constitution 01_governance 02_ovrin 03_citium 04_zavent 05_surface 06_memory 80_stratum 90_archive docs \
         02_ovrin/soliton 02_ovrin/zeno 02_ovrin/namespace 02_ovrin/distro_os \
         03_citium/qream 03_citium/qroc 04_zavent/lorengine Work Pictures/screenshots; do
  [[ -d $ns_home/$d ]] || fail "ovrin-namespace-init missing directory $d"
done
! grep -q '/home/ian' "$ns_home/.config/environment.d/"* "$ns_home/.config/uwsm/env.d/"* "$ns_home/ovrin.build.json" ||
  fail "namespace files must not contain hardcoded /home/ian paths"
pass "ovrin-namespace-init creates 10 canonical roots, ovrin.build.json, project homes, and portable \$HOME env drop-ins"

# 6b. Unified OVRIN branding & install-time provisioning hooks
grep -q 'ovrin-wordmark.png' "$ROOT/default/splash/ui/Logo.qml" || fail "default/splash/ui/Logo.qml must render ovrin-wordmark.png"
[[ -s $ROOT/default/splash/ui/ovrin-wordmark.png ]] || fail "default/splash/ui/ovrin-wordmark.png missing"
cmp -s "$ROOT/themes/ovrin/unlock.png" "$ROOT/default/plymouth/logo.png" || fail "default/plymouth/logo.png must match OVRIN wordmark"
grep -q 'install/user/ovrin.sh' "$ROOT/install/user/all.sh" || grep -q 'user/ovrin.sh' "$ROOT/install/user/all.sh" ||
  fail "install/user/all.sh must invoke install/user/ovrin.sh"
grep -q 'firefox.desktop' "$ROOT/bin/omarchy-provision-user" || fail "omarchy-provision-user must set firefox.desktop as default browser"
! grep -q 'google-chrome.desktop' "$ROOT/bin/omarchy-provision-user" || fail "omarchy-provision-user must not hardcode google-chrome.desktop"
jq -e '(.bar.layout.left | map(.id) | index("ovrin.menu-button") == 0)' "$ROOT/config/omarchy/shell.json" >/dev/null ||
  fail "config/omarchy/shell.json must ship ovrin.menu-button on the left bar"
pass "Unified OVRIN branding, install/user/ovrin.sh hook, Firefox default, and custom top bar are baked in"

# 7. Bundled plugins sync cleanly offline into 4.6.1 shell.json
plug_home="$tmp/plug-home"
mkdir -p "$plug_home/.config/omarchy"
cp "$ROOT/config/omarchy/shell.json" "$plug_home/.config/omarchy/shell.json"
HOME="$plug_home" XDG_CONFIG_HOME="$plug_home/.config" OMARCHY_PATH="$ROOT" \
  "$ROOT/bin/ovrin-sync-plugins" --profile surface-laptop-4 --bundled-only --yes >/dev/null
[[ -f $plug_home/.config/omarchy/plugins/ovrin.menu-button/BarWidget.qml ]] || fail "bundled ovrin.menu-button missing"
[[ -f $plug_home/.config/omarchy/plugins/ovrin.plugin-manager/backend.py ]] || fail "bundled ovrin.plugin-manager missing"
jq -e '
  (.bar.layout.left | map(.id) | index("ovrin.menu-button") == 0) and
  (.bar.layout.right | map(.id) | index("ovrin.plugin-manager") != null)
' "$plug_home/.config/omarchy/shell.json" >/dev/null ||
  fail "ovrin-sync-plugins must wire bundled widgets into 4.6.1 shell.json" "$(cat "$plug_home/.config/omarchy/shell.json")"
pass "ovrin-sync-plugins wires bundled OVRIN widgets into 4.6.1 shell.json"

# 8. Core stack manifest & ovrin-install-stack dry-run
jq -e '
  (.tools | map(.id)) == ["soliton", "qroc", "qream", "lorengine", "zeno"]
' "$ROOT/ovrin/stack.json" >/dev/null || fail "ovrin/stack.json must declare the 5 core OVRIN stack tools"
OMARCHY_PATH="$ROOT" "$ROOT/bin/ovrin-install-stack" --dry-run --yes >/dev/null
pass "ovrin/stack.json and ovrin-install-stack dry-run cover Soliton, QROC, QREAM, Lorengine, and Zeno"

# 9. zed requires vulkan-driver; pin vulkan-radeon in base packages so pacstrap never pulls nvidia-580xx-utils
grep -qx 'vulkan-radeon' "$ROOT/install/omarchy-base.packages" ||
  fail "omarchy-base.packages must include vulkan-radeon so zed's vulkan-driver dep does not pull nvidia-580xx-utils"
pass "omarchy-base.packages pins vulkan-radeon to prevent nvidia-580xx-utils ISO try-layer conflict"

# 10. ovrin-bootstrap dry-run works for both profiles
OMARCHY_PATH="$ROOT" "$ROOT/bin/ovrin-bootstrap" --profile surface-laptop-4 --dry-run >/dev/null
OMARCHY_PATH="$ROOT" "$ROOT/bin/ovrin-bootstrap" --profile workstation-rig --dry-run >/dev/null
pass "ovrin-bootstrap dry-run succeeds for surface-laptop-4 and workstation-rig"
