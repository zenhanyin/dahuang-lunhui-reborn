"""Package only the standalone Web export and the loopback launcher."""
from pathlib import Path
import hashlib
import zipfile

root = Path(__file__).parent
files = ["Play-Web.cmd", "README.md", "Godot-LICENSES.txt", "tests/serve.py"]
files.extend("build/web/" + f.name for f in sorted((root/"build/web").glob("index.*")))
for ext in ("js", "html", "pck", "wasm"):
    if "build/web/index." + ext not in files:
        raise SystemExit("Export Web first")
out = root/"build"/"P0-ART-01-Web.zip"
with zipfile.ZipFile(out,"w",zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for item in files:
        z.write(root/item,item)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
    for item in files:
        assert z.read(item) == (root/item).read_bytes()
print(out, out.stat().st_size, hashlib.sha256(out.read_bytes()).hexdigest())
