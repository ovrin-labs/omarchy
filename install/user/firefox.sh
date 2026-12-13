# Firefox is the default browser in OVRIN Omarchy. Ensure native Wayland
# rendering is enabled in the user session environment.
mkdir -p ~/.config/environment.d
echo "MOZ_ENABLE_WAYLAND=1" > ~/.config/environment.d/omarchy-firefox-wayland.conf
