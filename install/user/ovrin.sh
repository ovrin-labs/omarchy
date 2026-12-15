# Materialize the complete OVRIN institutional namespace, pre-installed core stack
# links, Nemo actions, Firefox defaults, and first-boot graphical service during
# ISO user provisioning (omarchy-provision-user).

export OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"

# 1. Full 10-root OVRIN namespace + ovrin.build.json + division/project dirs + env drop-ins + bookmarks.
"$OMARCHY_PATH/bin/ovrin-namespace-init"

# 2. Link pre-installed system OVRIN stack payloads (/usr/lib/ovrin/*) into ~/.local/lib
#    so tools that resolve ~/.local/lib/<tool>/current (Soliton, QROC, QREAM, Lorengine) work immediately.
mkdir -p "$HOME/.local/lib" "$HOME/.local/bin"
for tool in soliton qroc qream lorengine; do
  if [[ -d "/usr/lib/ovrin/$tool" ]]; then
    mkdir -p "$HOME/.local/lib/$tool/releases"
    ln -sfn "/usr/lib/ovrin/$tool" "$HOME/.local/lib/$tool/current"
  fi
done

# 3. Install Nemo right-click Hide/Unhide (.hidden) action.
if [[ -f "$OMARCHY_PATH/default/nemo/actions/ovrin-toggle-hidden.nemo_action" ]]; then
  mkdir -p "$HOME/.local/share/nemo/actions"
  cp -f "$OMARCHY_PATH/default/nemo/actions/ovrin-toggle-hidden.nemo_action" \
    "$HOME/.local/share/nemo/actions/ovrin-toggle-hidden.nemo_action"
fi

# 4. Enable first-graphical-login oneshot (sets Yaru-yellow icons on the 9 canon roots via GIO + Nemo dconf).
mkdir -p "$HOME/.config/systemd/user/graphical-session.target.wants"
ln -sfn /usr/lib/systemd/user/ovrin-first-boot.service \
  "$HOME/.config/systemd/user/graphical-session.target.wants/ovrin-first-boot.service"
