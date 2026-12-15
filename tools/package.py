"""Builds dist/SpeedMeter-<version>.zip from the SpeedMeter folder.

Entries use forward slashes and the folder name at the top level, which is what
CurseForge and other zip tools expect (PowerShell's Compress-Archive writes
backslashes). The build fails if the newest CHANGELOG.md entry is not the
version in the .toc. Usage (from the project root):  python tools/package.py
"""
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ADDON = "SpeedMeter"
SRC = ROOT / ADDON

toc = (SRC / f"{ADDON}.toc").read_text(encoding="utf-8")
version = re.search(r"^## Version:\s*(\S+)", toc, re.M).group(1)

changelog = (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")
first = re.search(r"^## (\S+)", changelog, re.M)
if not first or first.group(1) != version:
    sys.exit(f"CHANGELOG.md must start with an entry for {version}")

# Every file the .toc loads must exist (a typo there fails silently in game).
listed = [l.strip() for l in toc.splitlines() if l.strip() and not l.startswith("#")]
missing = [f for f in listed if not (SRC / f.replace("\\", "/")).is_file()]
if missing:
    sys.exit(f"Files listed in the .toc but missing: {', '.join(missing)}")

OUT = ROOT / "dist" / f"{ADDON}-{version}.zip"
OUT.parent.mkdir(exist_ok=True)
if OUT.exists():
    OUT.unlink()

with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    for path in sorted(SRC.rglob("*")):
        if path.is_file():
            z.write(path, f"{ADDON}/{path.relative_to(SRC).as_posix()}")
    z.write(ROOT / "LICENSE", f"{ADDON}/LICENSE")

with zipfile.ZipFile(OUT) as z:
    names = z.namelist()
print(f"{OUT.name}: {len(names)} files, {OUT.stat().st_size} bytes")
