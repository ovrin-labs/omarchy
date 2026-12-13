# In OVRIN Omarchy, Firefox is the primary browser and Chrome/Chromium is an
# optional developer browser. Only run Chromium profile hooks when installed.
if ! omarchy-cmd-present google-chrome-stable && ! omarchy-cmd-present chromium; then
  return 0 2>/dev/null || exit 0
fi

omarchy-install-chromium-copy-url
omarchy-install-chromium-ytdlp

# Its first profile starts on the system title bar, for Omarchy's titlebar when
# it floats. A lock left in the profile directory by the image build reads as a
# running browser, so the next login gets the retry.
omarchy-install-chromium-system-title-bar >/dev/null ||
  omarchy-provision-next-boot add omarchy-install-chromium-system-title-bar
