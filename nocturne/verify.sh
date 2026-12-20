#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
q=.config/quickshell/angelos
bash -n install.sh
for f in installer/{lib,steps}/*.sh; do bash -n "$f"; done
sh -n "$q/bin/angelos"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export ALYKARD_DRM="$tmp/drm" ALYKARD_CPUINFO="$tmp/cpu"
unset ALYKARD_PROFILE
mkdir -p "$tmp/drm/card0/device" "$tmp/drm/card1/device"
echo '12th Gen Intel(R) Core(TM) i3-1215U' > "$tmp/cpu"
profile(){ sh "$q/scripts/alykard-hardware.sh"; }
[[ $(profile) == standard ]]
echo 0x8086 > "$tmp/drm/card0/device/vendor"
[[ $(profile) == intel-uhd ]]
echo 0x10de > "$tmp/drm/card1/device/vendor"
[[ $(profile) == nvidia ]]
[[ $(ALYKARD_PROFILE=standard profile) == standard ]]
rm "$tmp/drm/card1/device/vendor"
echo 'Intel i7' > "$tmp/cpu"
[[ $(profile) == standard ]]
[[ $(ALYKARD_PROFILE=intel-uhd profile) == intel-uhd ]]
test -s "$q/patches/qtbase-723039-wayland-egl-threaded.patch"
test -s Pictures/Alykard/Eclipse.jpg
python3 - <<'PY'
import json,pathlib,re
q=pathlib.Path('.config/quickshell/angelos')
s=(q/'config/SettingsSchema.qml').read_text()
keys=set()
for line in s.splitlines():
    m=re.search('property JsonObject (\\w+):',line)
    if m: section=m[1]
    m=re.search('^        property \\w+ (\\w+):',line)
    if m: keys.add(section+'.'+m[1])
p=json.loads((q/'data/presets.json').read_text())['presets'][0]
assert p['id']=='nocturne' and set(p['set']) <= keys, set(p['set'])-keys
assert 'nocturne:' in (q/'config/Theme.qml').read_text()
assert not json.loads((q/'data/sponsor.json').read_text())['endpoint']
assert 'mays1r/AlykardOS-Dotfiles' in (q/'scripts/dotfiles-update.sh').read_text()
PY
echo 'Nocturne checks passed'
