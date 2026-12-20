"""Offline checks for login device policy and desktop art."""
import importlib.util
import json
from pathlib import Path
import sys

sys.dont_write_bytecode = True
shell = Path(__file__).resolve().parents[1] / ".config/quickshell/angelos"
spec = importlib.util.spec_from_file_location("login", shell / "scripts/login-devices.py")
login = importlib.util.module_from_spec(spec)
spec.loader.exec_module(login)
login.time.sleep = lambda _: None
a, b = "a" * 36, "b" * 36
status = "disconnected"
radio = "enabled"
calls = []
profiles = f"{a}:wifi:yes:0:100\n{b}:802-11-wireless:yes:0:200"
available = f"{a} | Home\n{b} | Saved"


def mock(*args):
    if args[:2] == ("bluetoothctl", "show"):
        return "Powered: yes"
    if args[-2:] == ("device", "status"):
        return "wlan0:wifi:" + status
    if args[-2:] == ("radio", "wifi"):
        return radio
    if "CONNECTIONS.AVAILABLE-CONNECTIONS" in args:
        return available
    if args[-2:] == ("connection", "show"):
        return profiles
    calls.append(args)
    return "ok" if len(calls) >= 3 or args[0] == "bluetoothctl" else None


login.run = mock
login.reconnect()
assert len(calls) == 3 and all(c[-3:] == (b, "ifname", "wlan0") for c in calls)
calls.clear()
for status in ("connected", "connecting (configuring)", "unavailable"):
    login.reconnect()
status = "disconnected"
radio = "disabled"
login.reconnect()
radio = "enabled"
profiles = f"{b}:wifi:no:0:200"
login.reconnect()
assert not calls
login.bluetooth_off()
assert calls == [("bluetoothctl", "power", "off")]
art = json.loads((shell / "data/fastfetch/angel.json").read_text())
assert len(set(map(len, art["rows"]))) == 1
assert set("".join(art["rows"])) <= set(art["palette"]) | {"."}
print("Login device policy and terminal art passed")
