"""One bounded recovery pass at Niri login. Never store credentials or change profiles."""
import json
import os
from pathlib import Path
import re
import subprocess
import time


def run(*args):
    try:
        proc = subprocess.run(args, env={**os.environ, "LC_ALL": "C"}, timeout=18,
                              capture_output=True, text=True, errors="replace")
    except (OSError, subprocess.TimeoutExpired):
        return None
    return proc.stdout.strip() if proc.returncode == 0 else None


def wifi_target():
    status = run("nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "device", "status")
    if status is None:
        return None
    devices = [r.split(":") for r in status.splitlines() if ":wifi:" in r]
    if any(d[-1].startswith("connected") for d in devices):
        return "done"
    if any("connecting" in d[-1] for d in devices):
        return None
    interface = next((d[0] for d in devices if d[-1] == "disconnected"), None)
    if not interface:
        return "done" if run("nmcli", "radio", "wifi") == "disabled" else None
    if run("nmcli", "radio", "wifi") == "disabled":
        return "done"
    available = run("nmcli", "-g", "CONNECTIONS.AVAILABLE-CONNECTIONS", "device", "show", interface)
    if not available:
        return None
    candidates = []
    rows = run("nmcli", "-t", "-f", "UUID,TYPE,AUTOCONNECT,AUTOCONNECT-PRIORITY,TIMESTAMP",
               "connection", "show")
    for line in (rows or "").splitlines():
        fields = line.split(":")
        if len(fields) != 5:
            continue
        uuid, kind, auto, priority, stamp = fields
        if kind not in ("802-11-wireless", "wifi") or auto != "yes":
            continue
        if not re.fullmatch("[a-fA-F0-9-]{36}", uuid) or uuid not in available:
            continue
        if stamp.isdigit() and int(stamp) and re.fullmatch("-?[0-9]+", priority):
            candidates.append((int(priority), int(stamp), uuid))
    return (max(candidates)[2], interface) if candidates else None


def reconnect():
    for delay in (5, 7, 12):
        time.sleep(delay)
        target = wifi_target()
        if target == "done":
            return
        if target and run("nmcli", "--wait", "14", "connection", "up", "uuid",
                          target[0], "ifname", target[1]) is not None:
            return


def bluetooth_off():
    for delay in (0, 2, 4):
        time.sleep(delay)
        state = run("bluetoothctl", "show")
        if state and "Powered: yes" in state:
            if run("bluetoothctl", "power", "off") is not None:
                return
        elif state and "Powered: no" in state:
            return


def main():
    if Path.home() != Path("/home/alykard") or not (Path.home() / ".nocturne-profile").is_file():
        return
    try:
        network = json.loads((Path.home() / ".config/angelos/settings.json").read_text()).get("network", {})
    except FileNotFoundError:
        network = {}
    except (OSError, ValueError, AttributeError):
        return
    if not isinstance(network, dict):
        return
    if network.get("bluetoothOffAtLogin", True):
        bluetooth_off()
    if network.get("retryWifi", True):
        reconnect()


if __name__ == "__main__":
    main()
