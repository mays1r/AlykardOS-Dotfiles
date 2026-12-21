from pathlib import Path
import json
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "services"))
import session

subprocess.run(["bash", "-n", "bin/alucard"], check=True)
subprocess.run(["sh", "-n", "session/launch"], check=True)
subprocess.run(["bash", "-n", "install.sh"], check=True)
session.time.sleep = lambda delay: None
attempts = []


def simulate(*args):
    if args[:2] == ("bluetoothctl", "power"):
        attempts.append("off")
        return ""
    if args[-1] == "wifi":
        return "enabled"
    if args[-1] == "device":
        return "wlan0:wifi:" + status
    if args[-1] == "wlan0" and args[1] == "-g":
        return "123 | home"
    if args[-1] == "show":
        return "123:yes:55\n456:no:100"
    if "up" in args:
        assert args[-3] == "123"
        attempts.append("wifi")
        return None
    raise AssertionError(args)


session.run = simulate
status = "disconnected"
session.devices({})
assert attempts == ["off", "wifi", "wifi", "wifi"]
attempts.clear()
for status in ("connected", "connecting", "unavailable"):
    session.devices({"btOff": False})
assert not attempts
assert session.reduced({"reduced": True})
print("Login policy passed")

from tempfile import TemporaryDirectory
with TemporaryDirectory() as tmp:
    drm = Path(tmp)
    cpu = "Intel Core i3-1215U"
    for idx, vendor in enumerate(["0x8086", "0x10de"]):
        path = drm / f"card{idx}/device"
        path.mkdir(parents=True)
        (path / "vendor").write_text(vendor)
        assert session.graphics(cpu, drm) == ["Intel UHD", "NVIDIA"][idx]
print("GPU selection passed")
