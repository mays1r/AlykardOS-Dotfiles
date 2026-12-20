"""Reproduce the Nocturne import from the exact public AngelOS commit."""
from pathlib import Path
import json, math, os, re, shutil, struct, subprocess, sys, tempfile, wave

BASE = '58216c915228ff14fb7e1d63889cfc2cdc87ab7e'
HERE = Path(__file__).resolve().parent
out = Path(sys.argv[1]).resolve()
if not os.environ.get('NOCTURNE_LOCAL'):
    out.mkdir()
    with tempfile.TemporaryDirectory() as tmp:
        def git(*args):
            subprocess.run(['git','-C',tmp,*args],check=True)
        git('init','-q')
        git('fetch','--depth=1','https://github.com/MixaDoDs/AngelOS-Dotfiles.git',BASE)
        git('read-tree',BASE)
        git('checkout-index','--all','--prefix='+str(out)+'/')
os.chdir(out)
q=Path('.config/quickshell/angelos')
def edit(path,a,b):
    f=Path(path)
    s=f.read_text()
    if a not in s:
        raise ValueError((str(f),a))
    f.write_text(s.replace(a,b))
def write_json(path,data):
    path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
Path('.github/workflows/angelos.yml').rename('docs/upstream-ci.yml.txt')
for lang in ('','.ru'):
    Path('README'+lang+'.md').rename('README'+lang+'.upstream.md')
shutil.copy(HERE/'README.md','README.md')
shutil.copy(HERE/'verify.sh','scripts/verify-nocturne.sh')
shutil.copy(HERE/'hardware.sh',q/'scripts/alykard-hardware.sh')
Path('Pictures/Alykard').mkdir()
shutil.copy(HERE/'eclipse.jpg','Pictures/Alykard/Eclipse.jpg')
for path in ['Pixel/wallhaven-p9qj59.png','wallpapers/wallhaven-1q2zd1.jpg','wallpapers/wallhaven-vg8mo8.jpg']:
    (Path('Pictures')/path).unlink()
for name,hz in [('hit',523),('miss',155),('perfect',784),('break',110)]:
    with wave.open(str(q/'plugins/osu-mini/sfx'/(name+'.wav')),'wb') as w:
        w.setparams((1,2,44100,0,'NONE','NONE'))
        w.writeframes(b''.join(struct.pack('<h',int(10000*min(1,i/160)*math.exp(-i/900)*math.sin(2*math.pi*hz*i/44100))) for i in range(7200)))
edit('THIRD-PARTY.md','Everything in this repository','Upstream statement (AngelOS only, before the Nocturne changes; the unverified files below were removed or replaced):\n\nEverything in this repository')
edit('LICENSE','Copyright (c) 2026 MixaDoDs','Copyright (c) 2026 MixaDoDs\nCopyright (c) 2026 mays1r (AlykardOS changes only)')
# Preserve lower-case protocol names, packaged paths, external repositories and legal notices.
for p in [Path('install.sh'),*Path('installer').rglob('*.sh'),*Path('.config/niri').rglob('*.kdl'),
          *Path('.local/bin').glob('*'),*q.rglob('*'),*Path('.config/systemd').rglob('*.service')]:
    if p.is_symlink() or not p.is_file() or p.name in ('qt-egl-fix.sh','angel-niri-install.sh','author-tools.sh','angel-niri.json'):
        continue
    if p.suffix not in ('.qml','.kdl','.py','.sh','.service','.desktop','.js','.json','') or any(k in p.parts for k in ('plugins','story','novel','patches','docs','tests')):
        continue
    try: old=p.read_text()
    except UnicodeError: continue
    if '\x00' in old: continue
    s=old.replace('MixaDoDs/AngelOS-Dotfiles','mays1r/AlykardOS-Dotfiles').replace('AngelOS-Dotfiles','AlykardOS-Dotfiles')
    s=s.replace('angelOS','AlykardOS').replace('https://www.donationalerts.com/r/mixaded','https://github.com/mays1r/AlykardOS-Dotfiles')
    s=s.replace('AlykardOS-quickshell (https://github.com/MixaDoDs)','AlykardOS-quickshell (https://github.com/mays1r)')
    if old!=s: p.write_text(s)
edit(q/'scripts/dotfiles-update.sh','LEGACY="https://github.com/MixaDoDs/PixelStreetArt_Dotfiles_Niri"','LEGACY="$OFFICIAL"')
edit(q/'scripts/author-tools.sh','set -u','set -u\n# The upstream private toolset is not part of this fork.\nif [ "${1:-}" = status ]; then echo "absent no-access -"; exit 0; fi\necho "Private AngelOS author tools are unavailable in Nocturne" >&2; exit 1')
edit('installer/steps/75-author.sh','offer_author_tools() {','offer_author_tools() {\n  return 0  # no upstream owner integrations')
sponsor=q/'modules/settings/catalog/Sponsor.qml'
s=sponsor.read_text()
s=re.sub(r'    subtitle: .*','    subtitle: I18n.t("Сборка mays1r на базе AngelOS от MixaDoDs", "Maintained by mays1r, based on AngelOS by MixaDoDs")',s)
s=re.sub(r'text: I18n.t\("Любая сумма.*','text: "github.com/mays1r/AlykardOS-Dotfiles"',s)
s=s.replace('Задонатить через DonationAlerts','AlykardOS · Nocturne').replace('Donate via DonationAlerts','AlykardOS · Nocturne').replace('Задонатить ♡','Открыть GitHub').replace('Donate ♡','Open GitHub')
sponsor.write_text(s)
edit(q/'config/Theme.qml','            gruvbox: {','''            nocturne: {
                name: "Nocturne · mays1r",
                dark: {
                    desk: "#121117", face: "#211e25", faceAlt: "#38313b",
                    text: "#f7edde", textDim: "#c4b7b7", accent: "#ef8194",
                    accent2: "#c6c8d2", title1: "#82233c", title2: "#491c2d",
                    edge: "#110f15", sunken: "#17151c", shadow: "#09090d"
                },
                light: {
                    desk: "#d5c9c0", face: "#f4ebdd", faceAlt: "#e9dbce",
                    text: "#271d25", textDim: "#624c53", accent: "#84233e",
                    accent2: "#49475c", title1: "#83243e", title2: "#4d2332"
                }
            },
            gruvbox: {''')
schema=q/'config/SettingsSchema.qml'
defaults={'appearance.flavor':'nocturne','appearance.opacity':0.94,'bar.startLabel':'Alykard',
          'bar.workspaceStyle':'icons','wallpaper.live':False,'wallpaper.video':False,
          'wallpaper.releaseMark':False,'wallpaper.sceneSounds':False,'wallpaper.duration':420,
          'y2k.sparkles':False,'y2k.helper':False,'y2k.settingsMusic':False,'y2k.boot':False,
          'windows.inactiveDim':False,'windows.pixelCorners':False,'windows.pixelShadow':False,
          'windows.pixelOverview':False,'lock.replay':False,'workspaces.heartAnim':'slide'}
settings={**defaults,'wallpaper.fallback':'~/Pictures/Alykard/Eclipse.jpg','setup.telemetry':'no'}
lines=schema.read_text().splitlines()
found=set()
section=''
for i,line in enumerate(lines):
    group=re.search(r'property JsonObject (\w+):',line)
    if group: section=group[1]
    m=re.match(r'(        property \w+ (\w+): )("[^"]*"|[\d.]+|true|false)(.*)',line)
    if m and (key:=section+'.'+m[2]) in settings:
        lines[i]=m[1]+json.dumps(settings[key])+m[4]
        found.add(key)
assert found==settings.keys(), settings.keys()-found
schema.write_text('\n'.join(lines)+'\n')
presets=q/'data/presets.json'
data=json.loads(presets.read_text())
data['presets'][0].update(ru='AngelOS · эффекты',en='AngelOS · effects',set={k:True for k in ['y2k.helper','y2k.sparkles','y2k.boot','wallpaper.live','wallpaper.video','wallpaper.sceneSounds','y2k.settingsMusic']})
data['presets'].insert(0,dict(id='nocturne',icon='moon',ru='Nocturne',en='Nocturne',hintRu='Графит, вино и сталь · mays1r',hintEn='Graphite, wine and steel · mays1r',pointsRu=['плавный интерфейс','статичный фон','без фоновых частиц'],pointsEn=['smooth interface','still wallpaper','no idle particles'],set={**defaults,'appearance.mode':'dark','appearance.motion':'full','appearance.blur':True,'appearance.shadows':True}))
write_json(presets,data)
# Keep the stock renderer selection and the upstream NVIDIA plugin, split menu and Settings caching.
cli=q/'bin/angelos'
edit(cli,'case "$1" in\n  ""|help','case "$1" in\n  hardware) exec sh "$SHELL_DIR/scripts/alykard-hardware.sh" ;;\n  ""|help')
edit(cli,'  if [ -z "${ANGELOS_SETTINGS_WARM:-}" ]; then','''  if [ -z "${ANGELOS_SETTINGS_WARM:-}" ]; then
    profile="$(sh "$SHELL_DIR/scripts/alykard-hardware.sh" || echo standard)"''')
edit(cli,'      ANGELOS_SETTINGS_WARM=1','''      if [ "$profile" = intel-uhd ]; then
        ANGELOS_SETTINGS_WARM=0
        export ALYKARD_KEEP_MENU=1
      else
        ANGELOS_SETTINGS_WARM=1
      fi''')
edit(q/'modules/LazyWindows.qml','bool launcherWarm: Quickshell.env("ANGELOS_SETTINGS_WARM") !== "0"','bool launcherWarm: (Quickshell.env("ANGELOS_SETTINGS_WARM") !== "0" || Quickshell.env("ALYKARD_KEEP_MENU") === "1")')
edit(q/'services/Shell.qml','e.ANGELOS_SETTINGS_WARM = null;', 'e.ANGELOS_SETTINGS_WARM = null;\n        e.ALYKARD_KEEP_MENU = null;')
edit('installer/steps/60-shell.sh','    ln -sfn "$shell_dir/bin/angelos" "$HOME_DIR/.local/bin/angelos"','''    ln -sfn "$shell_dir/bin/angelos" "$HOME_DIR/.local/bin/angelos"
    if [[ ! -e "$HOME_DIR/.local/bin/alykard" && ! -L "$HOME_DIR/.local/bin/alykard" ]]; then
      ln -s angelos "$HOME_DIR/.local/bin/alykard"
    fi''')
edit('install.sh','ARGS=("$@")','''# Nocturne: keep stock Niri and the current login setup unless explicitly requested.
: "${ANGEL_NIRI:=0}" "${INSTALL_SDDM:=0}" "${FISH_DEFAULT:=0}" "${DEVICE_ACCESS:=0}"
: "${INTRO_SOUNDS:=0}" "${MINIMIZE_HOOK:=0}"
if [[ "${1:-}" == --check ]]; then
  bash "$ROOT/scripts/verify-nocturne.sh"
  printf 'AlykardOS · mays1r · '
  sh "$ROOT/.config/quickshell/angelos/scripts/alykard-hardware.sh"
  if command -v niri >/dev/null; then niri validate -c "$ROOT/.config/niri/config.kdl"
  else echo 'niri not installed. Validation skipped.'; fi
  exit 0
fi
case "${1:-}" in
  ""|-h|--help) ;;
  *) echo "AlykardOS: bash install.sh [--check|--help]" >&2; exit 2 ;;
esac
ARGS=("$@")''')
edit('installer/steps/15-questions.sh','[[ "$DESKTOP_SHELL" == angelos ]] &&\n    lines+=("$(_ \'• you join','[[ "$DESKTOP_SHELL" == angelos && "$DEVICE_ACCESS" == 1 ]] &&\n    lines+=("$(_ \'• you join')
for a,b in [('#ff8fc7','#ef8194'),('#ff4fa3','#dc536d'),('#c9a7ff','#c6c8d2'),('#fff0f7','#f7edde'),('#b48aa6','#c4b7b7'),('AlykardOS setup ♡','AlykardOS · mays1r')]:
    edit('installer/lib/tui.sh',a,b)
animation=Path('.config/niri/cfg/animation.kdl')
s=animation.read_text()
Path('docs/pixel-animation.kdl').write_text(s)
animation.write_text(s[:s.index('        window-open {')]+'''        window-open {
            duration-ms 165
            curve "ease-out-quad"
        }
        window-close {
            duration-ms 135
            curve "ease-out-quad"
        }
'''+s[s.index('        horizontal-view-movement {'):])
edit('.config/niri/angelos.kdl','#b146c2','#b73b58')
subprocess.run(['bash','scripts/verify-nocturne.sh'],check=True)
