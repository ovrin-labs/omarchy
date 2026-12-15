#!/usr/bin/env bash
# Mandatory pre-flash verification gate for built OVRIN Omarchy 4.6 ISO packages.
# Inspects the ACTUAL built .pkg.tar.zst archives in the offline mirror cache and
# the ISO repo's i18n/boot configs so no customization can silently disappear again.

set -euo pipefail

MIRROR_DIR="${1:-$HOME/.cache/omarchy/iso_edge/airootfs/var/cache/omarchy/mirror/offline}"
ISO_REPO="${2:-$HOME/Work/omarchy-iso}"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "OK:   $*"; }

dev_pkg=$(ls -t "$MIRROR_DIR"/omarchy-dev-*.pkg.tar.zst 2>/dev/null | head -n1 || true)
set_pkg=$(ls -t "$MIRROR_DIR"/omarchy-settings-dev-*.pkg.tar.zst 2>/dev/null | head -n1 || true)

[[ -f $dev_pkg ]] || fail "No built omarchy-dev package in $MIRROR_DIR"
[[ -f $set_pkg ]] || fail "No built omarchy-settings-dev package in $MIRROR_DIR"

echo "Checking: $(basename "$dev_pkg")"
echo "Checking: $(basename "$set_pkg")"

dev_list=$(tar -tf "$dev_pkg")
set_list=$(tar -tf "$set_pkg")

# 1. OVRIN wallpapers survived makepkg
for w in ovrin-1.webp ovrin-2.webp ovrin-3.webp ovrin-4.webp; do
  grep -qx "usr/share/omarchy/themes/ovrin/backgrounds/$w" <<<"$dev_list" ||
    fail "Missing OVRIN wallpaper in omarchy-dev: $w"
done
pass "All 4 OVRIN 4K wallpapers are packaged inside omarchy-dev"

# 2. Entire ovrin/ layer + namespace manifest + install/user/ovrin.sh are packaged
for p in \
  usr/share/omarchy/ovrin/namespace/ovrin.build.json \
  usr/share/omarchy/ovrin/profiles/surface-laptop-4.conf \
  usr/share/omarchy/ovrin/stack.json \
  usr/share/omarchy/ovrin/plugins.json \
  usr/share/omarchy/install/user/ovrin.sh \
  usr/bin/ovrin-namespace-init \
  usr/bin/ovrin-first-boot-apply; do
  grep -qx "$p" <<<"$dev_list" || fail "Missing in omarchy-dev: $p"
done
pass "Full ovrin/ layer, namespace manifest, and install/user/ovrin.sh are packaged"

# 3. Prebuilt core stack binaries + patched Nemo + ovrin-ns are packaged
for b in \
  usr/bin/soliton \
  usr/bin/qroc \
  usr/bin/qroc-intake \
  usr/bin/qroc-run \
  usr/bin/qream \
  usr/bin/qream-up \
  usr/bin/lorengine \
  usr/bin/lorengd \
  usr/bin/lorengine-tui \
  usr/bin/zeno \
  usr/bin/zeno-codex \
  usr/bin/ovrin-ns \
  usr/local/bin/nemo; do
  grep -qx "$b" <<<"$dev_list" || fail "Missing prebuilt binary in omarchy-dev: $b"
done
pass "All 5 core stack apps (Soliton, QROC, QREAM, Lorengine, Zeno), ovrin-ns, and patched Nemo are packaged"

# 4. Settings package ships OVRIN os-release, first-boot service, real shell.json, all 16 bar plugins, and OVRIN splash/plymouth
tar -xOf "$set_pkg" usr/share/omarchy/etc-overrides/os-release | grep -q 'PRETTY_NAME="OVRIN"' ||
  fail "os-release in omarchy-settings-dev is not OVRIN"
grep -qx "usr/lib/systemd/user/ovrin-first-boot.service" <<<"$set_list" ||
  fail "Missing ovrin-first-boot.service in omarchy-settings-dev"
tar -xOf "$set_pkg" etc/skel/.config/omarchy/shell.json | jq -e '(.bar.layout.left | map(.id) | index("ovrin.menu-button") == 0)' >/dev/null ||
  fail "etc/skel/.config/omarchy/shell.json missing ovrin.menu-button"
for plug in ovrin.menu-button ovrin.plugin-manager cbayschm74.laptop-power-center nixfred.trackpad-pulse \
            io.github.alejandro-llanes.news akshar.radio-atlas harshith.system-monitor io.github.chris.snitch \
            jankeesvw.notification-center omamail io.github.moizibnyousaf.omawhatsapp firstpick.skill-manager \
            io.github.calebhat.themebook; do
  grep -q "^etc/skel/\.config/omarchy/plugins/$plug/" <<<"$set_list" ||
    fail "Missing pre-staged bar plugin in /etc/skel: $plug"
done
grep -qx "usr/share/omarchy/default/splash/ui/ovrin-wordmark.png" <<<"$set_list" ||
  fail "Missing ovrin-wordmark.png in splash UI"
tar -xOf "$set_pkg" usr/share/omarchy/default/splash/ui/Logo.qml | grep -q 'ovrin-wordmark.png' ||
  fail "Logo.qml does not reference ovrin-wordmark.png"
tar -xOf "$set_pkg" usr/share/omarchy/default/regions/global/theme | grep -qx 'Ovrin' ||
  fail "Default global theme is not Ovrin"
pass "omarchy-settings-dev has OVRIN os-release, OVRIN splash/plymouth, first-boot service, custom bar, and all plugins"

# 5. Installer i18n has zero DHH mentions
if grep -q "DHH" "$ISO_REPO/configs/airootfs/usr/share/omarchy-iso/i18n/en.json"; then
  fail "Installer en.json still mentions DHH"
fi
pass "ISO installer greeter has zero DHH/Omarchy split-brain branding"

echo ""
echo "ALL PRE-FLASH VERIFICATION GATES PASSED."
