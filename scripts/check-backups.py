"""Inventory a single installation without running any desktop scripts."""
from pathlib import Path
import argparse, os, re, tarfile, tempfile
from collections import Counter

parser = argparse.ArgumentParser()
parser.add_argument("stamp", help="YYYYMMDD-HHMMSS")
parser.add_argument("--save", action="store_true", help="copy backups to a new private archive")
args = parser.parse_args()
if not re.fullmatch(r"[0-9]{8}-[0-9]{6}", args.stamp):
    parser.error("invalid timestamp")
home = Path.home().resolve()
suffix = ".bak." + args.stamp
log = Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state") / "angelos" / ("install-" + args.stamp + ".log")
expected = set()
if log.is_file():
    for line in log.read_text(errors="replace").splitlines():
        if "backup: ~/" in line and line.endswith(suffix):
            expected.add(line.split("backup: ~/", 1)[1])
found = {}
for name in (".config", ".local/bin"):
    base = home / name
    if base.resolve() != base:
        print("Skipping linked directory:", name)
        continue
    for f in base.rglob("*" + suffix):
        if f.is_symlink() or f.is_file():
            found[str(f.relative_to(home))] = f
print("Backups on disk:",len(found), "Log entries:",len(expected) if expected else "unavailable")
for folder,count in sorted(Counter('/'.join(k.split('/')[:2]) for k in found).items()):
    print(folder,count)
if not found:
    raise SystemExit("No matching backups. Do not restore automatically.")
if args.save:
    fd, path = tempfile.mkstemp(dir=home, prefix="desktop-backup-"+args.stamp+"-",suffix=".tar")
    with os.fdopen(fd,"wb") as out, tarfile.open(fileobj=out,mode="w",dereference=False) as archive:
        for relative,f in found.items():
            archive.add(f,arcname=relative,recursive=False)
    with tarfile.open(path) as archive:
        if set(archive.getnames()) != set(found):
            raise SystemExit("Archive inventory mismatch")
    print("Saved:",path)
if expected - found.keys():
    raise SystemExit("Missing logged backups: "+str(len(expected-found.keys())))
