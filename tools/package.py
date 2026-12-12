"""Create deterministic role-specific release archives from the built ROMs."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parents[1]
build = root / "build"
dist = root / "dist"
suite_version = (root / "VERSION").read_text().strip()
catalog = json.loads((root / "tests.json").read_text())
tests = catalog["tests"]
assert len({t["id"] for t in tests}) == len(tests)
assert len({t["rom"] for t in tests}) == len(tests)
assert {p.name for p in build.glob("*.gb*") if p.suffix in (".gb", ".gbc")} == {t["rom"] for t in tests}
dist.mkdir(exist_ok=True)

def archive(path, files):
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as z:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(name)
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, data)
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        assert {n: z.read(n) for n in z.namelist()} == files

for role in ("verify", "measure"):
    entries = []
    files = {"LICENSE": (root / "LICENSE").read_bytes()}
    for test in tests:
        if test["role"] != role:
            continue
        if not (root / test["guide"]).is_file():
            raise ValueError(f"Missing guide for {test['id']}")
        path = f'{test["subsystem"]}/{test["rom"]}'
        data = (build / test["rom"]).read_bytes()
        files[path] = data
        entry = dict(deepcopy(test), rom=path, sha256=hashlib.sha256(data).hexdigest())
        if entry["expected"]:
            for profile, expected in entry["expected"].items():
                for index, step in enumerate([expected, *expected.get("steps", [])]):
                    if "framebuffer" not in step:
                        continue
                    source = root / step["framebuffer"]
                    suffix = f"-{index}" if index else ""
                    target = f'expected/{test["subsystem"]}/{Path(test["rom"]).stem}/{profile}{suffix}.png'
                    files[target] = source.read_bytes()
                    step["framebuffer"] = target
        entries.append(entry)
    files["manifest.json"] = (json.dumps(dict(schema_version=catalog["schema_version"], suite_version=suite_version, tests=entries), indent=2) + "\n").encode()
    files["SHA256SUMS"] = "".join(f"{hashlib.sha256(data).hexdigest()}  {name}\n" for name, data in sorted(files.items())).encode()
    archive(dist / f"vibe-gb-tests-{role}.zip", files)
