# Detect x86_64 Surface devices which require Surface Aggregator Module (SAM)
# and HID keyboard modules inside the initramfs so the built-in keyboard works
# at the early LUKS unlock prompt (Plymouth / omarchy-splash).
#
# Upstream Omarchy aborted whenever `lsmod | grep pinctrl_` was empty, which
# breaks Microsoft Surface Laptop 4 (AMD) because `pinctrl_amd` is compiled
# into the Arch kernel (=y) rather than shipped as a loadable module.
# It also overwrote MODULES=(...) instead of appending MODULES+=(...) and
# hardcoded Intel-only `intel_lpss_pci`.
mkinitcpio_dir=${OMARCHY_SURFACE_MKINITCPIO_DIR:-/etc/mkinitcpio.conf.d}
cpuinfo_file=${OMARCHY_SURFACE_CPUINFO:-/proc/cpuinfo}

if omarchy-hw-surface && omarchy-hw-x86; then
  product_name="${OMARCHY_SURFACE_PRODUCT_NAME:-$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)}"
  echo "Detected Surface Device: ${product_name:-unknown}"

  case "$product_name" in
    "Surface Laptop 3"|"Surface Laptop 4"|"Surface Laptop 5"|"Surface Laptop Studio"|"Surface Pro 7"|"Surface Pro 8"|"Surface Pro 9")
      ;;
    *)
      echo "Untested Surface Device: ${product_name:-unknown}; applying standard Surface SAM input initramfs modules."
      ;;
  esac

  is_amd=0
  is_intel=0
  if [[ -r $cpuinfo_file ]]; then
    grep -qi 'AuthenticAMD' "$cpuinfo_file" && is_amd=1
    grep -qi 'GenuineIntel' "$cpuinfo_file" && is_intel=1
  fi

  # Collect any loaded pinctrl_* modules (Intel LPSS platforms load these as
  # modules; AMD platforms compile pinctrl_amd into the kernel image).
  if [[ -n ${OMARCHY_SURFACE_LSMOD:-} ]]; then
    pinctrl_raw=$(printf '%s\n' "$OMARCHY_SURFACE_LSMOD")
  else
    pinctrl_raw=$(lsmod 2>/dev/null || true)
  fi
  mapfile -t pinctrl_modules < <(awk '$1 ~ /^pinctrl_/ { print $1 }' <<<"$pinctrl_raw")

  modules=()
  if (( ${#pinctrl_modules[@]} > 0 )); then
    modules+=("${pinctrl_modules[@]}")
  fi
  if (( is_intel )) && (( ! is_amd )); then
    modules+=(intel_lpss_pci)
  fi

  # Core Surface SAM + HID keyboard stack required at early LUKS unlock on
  # both AMD and Intel x86_64 Surface laptops.
  modules+=(
    8250_dw
    surface_aggregator
    surface_aggregator_registry
    surface_aggregator_hub
    surface_hid_core
    surface_hid
    surface_kbd
  )

  # Deduplicate while preserving order.
  dedup_modules=()
  for mod in "${modules[@]}"; do
    skip=0
    for existing in "${dedup_modules[@]}"; do
      if [[ $existing == "$mod" ]]; then
        skip=1
        break
      fi
    done
    (( skip )) || dedup_modules+=("$mod")
  done

  mkdir -p "$mkinitcpio_dir"
  # Remove legacy clobbering drop-in if present from an older install.
  rm -f "$mkinitcpio_dir/surface_device_modules.conf"

  {
    printf '# Surface x86_64 SAM keyboard/HID early-boot modules (%s)\n' "${product_name:-Surface}"
    printf '# Appends via MODULES+=(...) so earlier mkinitcpio drop-ins are preserved.\n'
    printf 'MODULES+=(%s)\n' "${dedup_modules[*]}"
  } > "$mkinitcpio_dir/95-surface-sam-input.conf"

  echo "Configured Surface initramfs input modules in $mkinitcpio_dir/95-surface-sam-input.conf: ${dedup_modules[*]}"
fi
