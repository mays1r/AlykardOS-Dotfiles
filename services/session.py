"""Сессионные настройки. Не затрагиваем другие профили."""
import json
import os
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
KDL = ROOT / ".config/niri"
STATE = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "desktop.json"
COLORS = {"blood": "#ff5663", "steel": "#c2cfde", "eclipse": "#efa86a"}


def run(*args):
    try:
        result = subprocess.run(args, text=True, capture_output=True, timeout=16,
                                env={**os.environ, "LC_ALL": "C"})
        return result.stdout.strip() if result.returncode == 0 else None
    except (OSError, subprocess.TimeoutExpired):
        return None


def read():
    try:
        data = json.loads(STATE.read_text())
        return data if isinstance(data, dict) else {}
    except (ValueError, OSError):
        return {}


def write(path, data):
    tmp = path.with_suffix(f".{os.getpid()}.tmp")
    tmp.write_text(data)
    tmp.replace(path)


def reduced(settings):
    if "reduced" in settings:
        return settings["reduced"]
    return run("gsettings", "get", "org.gnome.desktop.interface", "enable-animations") == "false"


def apply(settings):
    color = COLORS.get(settings.get("theme"), COLORS["blood"])
    text = 'layout { focus-ring { active-color "' + color + '"; }; }\n'
    if reduced(settings):
        text += "animations { off; }\n"
    write(KDL / "motion.kdl", text)
    if run("niri", "validate", "-c", str(KDL / "config.kdl")) is None:
        write(KDL / "motion.kdl", "// No overrides\n")
        raise SystemExit("Invalid Niri settings")
    run("niri", "msg", "action", "load-config-file")


def devices(settings):
    if settings.get("btOff", True):
        for delay in (1, 3, 6):
            time.sleep(delay)
            if run("bluetoothctl", "power", "off") is not None:
                break
    if not settings.get("wifi", True):
        return
    for delay in (4, 8, 14):
        time.sleep(delay)
        if run("nmcli", "radio", "wifi") == "disabled":
            break
        status = run("nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "device") or ""
        radios = [s.split(":") for s in status.splitlines() if ":wifi:" in s]
        if any(s[-1].startswith("connected") for s in radios):
            break
        if not radios or any(s[-1] != "disconnected" for s in radios):
            continue
        device = radios[0][0]
        available = run("nmcli", "-g", "CONNECTIONS.AVAILABLE-CONNECTIONS", "device", "show", device) or ""
        profiles = run("nmcli", "-t", "-f", "UUID,AUTOCONNECT,TIMESTAMP", "connection", "show") or ""
        choices = [(int(t), uid) for uid, auto, t in (line.split(":") for line in profiles.splitlines()
                   if line.count(":") == 2) if auto == "yes" and t.isdigit() and int(t) and uid in available]
        if choices and run("nmcli", "-w", "12", "connection", "up", "uuid", max(choices)[1], "ifname", device) is not None:
            break


def graphics(cpu, drm):
    vendors = {p.read_text().strip() for p in drm.glob("card[0-9]*/device/vendor")}
    if "0x10de" in vendors:
        return "NVIDIA"
    return "Intel UHD" if "i3-1215U" in cpu and vendors == {"0x8086"} else "Auto"


if __name__ == "__main__":
    action = sys.argv[1]
    if action == "save":
        settings = json.loads(sys.argv[2])
        write(STATE, json.dumps(settings))
        apply(settings)
    elif action == "theme":
        print(read().get("theme", "blood"))
    elif action == "login":
        settings = read()
        # В старых версиях Niri оставляем Ctrl+Esc.
        candidate = KDL / "probe.tmp"
        candidate.write_text('binds { Mod { release { spawn "alucard" "start"; }; }; }\n')
        valid = run("niri", "validate", "-c", str(candidate)) is not None
        write(KDL / "super.kdl", candidate.read_text() if valid else "// Ctrl+Esc\n")
        candidate.unlink()
        apply(settings)
        devices(settings)
    elif action == "read":
        data = read()
        data["reduced"] = reduced(data)
        data["gpu"] = os.environ.get("ALUCARD_GPU", "Auto")
        print(json.dumps(data))
    elif action == "gpu":
        print(graphics(Path("/proc/cpuinfo").read_text(), Path("/sys/class/drm")))
