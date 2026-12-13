# Microsoft Surface Laptop 4 (AMD Ryzen / Renoir) hardware provisioning.
#
# Verified hardware characteristics:
# - CPU/iGPU: AMD Ryzen Surface Edition + Radeon Vega iGPU (amdgpu / vulkan-radeon)
# - RAM: Typically 8 GiB (handled by install/hardware/low-memory.sh: full-RAM zstd zram + vm.swappiness=100)
# - Keyboard (045E:09AE) & Touchpad (045E:09AF): Surface Aggregator Module (SAM) HID
#   -> Early LUKS unlock handled by install/hardware/fix-surface-keyboard.sh (95-surface-sam-input.conf)
# - Touchscreen (MSHW0231 / 045E:0C19): AMD HID-over-SPI (NOT Intel IPTSD).
#   Upstream mainline support is optional/experimental; we intentionally avoid
#   forcing out-of-tree DKMS kernel modules automatically.

cpuinfo_file=${OMARCHY_SURFACE_CPUINFO:-/proc/cpuinfo}
product_name="${OMARCHY_SURFACE_PRODUCT_NAME:-$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)}"

if omarchy-hw-surface && omarchy-hw-x86 && [[ $product_name == "Surface Laptop 4" ]] && [[ -r $cpuinfo_file ]] && grep -qi 'AuthenticAMD' "$cpuinfo_file"; then
  echo "Detected Microsoft Surface Laptop 4 (AMD)"

  # Ensure AMD Mesa Vulkan driver is queued for the Radeon Vega iGPU.
  OMARCHY_PKG_DEFER=1 omarchy-pkg-add vulkan-radeon

  # Record hardware note for diagnostics & ovrin-bootstrap profile autodetection.
  hw_dir="${OMARCHY_HARDWARE_STATE_DIR:-/var/lib/omarchy/hardware}"
  mkdir -p "$hw_dir"
  cat >"$hw_dir/surface-laptop-4-amd.txt" <<'NOTE'
device=Microsoft Surface Laptop 4 (AMD)
profile=surface-laptop-4
keyboard_initramfs=/etc/mkinitcpio.conf.d/95-surface-sam-input.conf
gpu=amdgpu (vulkan-radeon)
memory_profile=low-memory (zstd full-RAM zram via install/hardware/low-memory.sh)
touchscreen_note=AMD HID-over-SPI (MSHW0231 / 045E:0C19); do not install Intel iptsd.
NOTE
fi
