#!/bin/sh
# Called once on startup. PCI vendor files avoid waking a discrete GPU via GL.
profile=${ALYKARD_PROFILE:-auto}
case "$profile" in
  auto)
    intel=0
    other=0
    nvidia=0
    for vendor in "${ALYKARD_DRM:-/sys/class/drm}"/card[0-9]*/device/vendor; do
      [ -r "$vendor" ] || continue
      case "${vendor##*/card}" in *-*/device/vendor) continue ;; esac
      read -r id < "$vendor" || continue
      case "$id" in
        0x10de) nvidia=1 ;;
        0x8086) intel=1 ;;
        *) other=1 ;;
      esac
    done
    profile=standard
    if [ "$nvidia" = 1 ]; then
      profile=nvidia
    elif [ "$intel:$other" = 1:0 ] && grep -qi 'i3-1215U' "${ALYKARD_CPUINFO:-/proc/cpuinfo}"; then
      profile=intel-uhd
    fi ;;
  intel-uhd|standard|nvidia) ;;
  *) printf 'Unknown ALYKARD_PROFILE: %s\n' "$profile" >&2; exit 2 ;;
esac
printf '%s\n' "$profile"
