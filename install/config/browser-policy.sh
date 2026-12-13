source "$OMARCHY_PATH/install/helpers/browser-policy.sh"
browser_policy_setup_dir /etc/opt/chrome/policies/managed
browser_policy_setup_dir /etc/chromium/policies/managed

if [[ -d /usr/lib/firefox ]]; then
  browser_policy_setup_firefox_distribution /usr/lib/firefox/distribution
fi
