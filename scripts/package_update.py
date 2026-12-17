"""Create an authenticated-by-HTTPS release manifest and a compressed executable package."""
from pathlib import Path
import hashlib
import json
import re
import zipfile

root = Path(__file__).resolve().parents[1]
version = re.search(r'^config/version="([0-9]+\.[0-9]+\.[0-9]+)"$', (root / "godot/project.godot").read_text(), re.M)
if not version:
    raise SystemExit("No stable project version")
binary = root / "build/The_Last_Doctrine.exe"
archive = root / "build/The_Last_Doctrine_Windows.zip"
if not binary.is_file() or binary.stat().st_size < 1024:
    raise SystemExit("Missing exported binary")
with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    z.write(binary, binary.name)
with zipfile.ZipFile(archive) as z:
    if z.namelist() != [binary.name] or z.testzip() is not None:
        raise SystemExit("Invalid update package")
def describe(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return {"name": p.name, "size": p.stat().st_size, "sha256": h.hexdigest()}
manifest = {"schema": 1, "tag": "v" + version.group(1), "package": describe(archive), "executable": describe(binary)}
(root / "build/tld-update.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print(json.dumps(manifest, indent=2))
