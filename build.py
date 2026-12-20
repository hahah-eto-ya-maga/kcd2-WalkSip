"""Build WalkSip from ordered Lua sections without a runtime module loader."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import io
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
DIST = ROOT / "dist"
PAK = "Data/walksip.pak"
SCRIPT = "Scripts/Mods/walksip.lua"


def assemble():
    order = (ROOT / "order.txt").read_text().splitlines()
    source = ROOT / "src"
    found = {f.relative_to(source).as_posix() for f in source.rglob("*.lua")}
    if len(order) != len(found) or set(order) != found:
        raise ValueError(f"Check order.txt for duplicates or missing files: {found ^ set(order)}")
    settings = {}
    for line in (ROOT / "tuning.ini").read_text(encoding="utf-8-sig").splitlines():
        line = line.partition("#")[0].strip()
        if not line:
            continue
        key, value = map(str.strip, line.split("=", 1))
        if key in settings or not re.fullmatch(r"-?(?:\d+|\d*\.\d+)", value):
            raise ValueError(line)
        settings[key] = value
    sections = []
    for name in order:
        text = (source / name).read_text(encoding="utf-8-sig")
        sections.append(text if text.endswith("\n") else text + "\n")
    text = "".join(sections)
    token = re.compile(r"\bWS_([A-Z0-9_]+)\b")
    diff = set(token.findall(text)) ^ settings.keys()
    if diff:
        raise ValueError(f"Settings mismatch: {diff}")
    return token.sub(lambda m: settings[m[1]], text).encode()


def verify(files):
    with ZipFile(ROOT / "backup/WalkSip-0.16.3.zip") as old:
        if set(old.namelist()) != {"walksip/" + f for f in files}:
            raise ValueError("File list changed")
        for name, file in files.items():
            previous = old.read("walksip/" + name)
            if name != PAK:
                if file.read_bytes() != previous:
                    raise ValueError(name)
                continue
            with ZipFile(io.BytesIO(previous)) as a, ZipFile(file) as b:
                if sorted(a.namelist()) != sorted(b.namelist()):
                    raise ValueError("PAK contents changed")
                for key in a.namelist():
                    if a.read(key) != b.read(key):
                        raise ValueError(key)
                print("Verified against 0.16.3 including Lua and all", len(a.namelist()), "PAK entries")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline", action="store_true", help="Require original 0.16.3 content")
    parser.add_argument("--test", action="store_true")
    parser.add_argument("--lua-only", action="store_true")
    args = parser.parse_args()
    lua = assemble()
    DIST.mkdir(exist_ok=True)
    (DIST / "walksip.lua").write_bytes(lua)
    if args.test:
        for case in ("gameplay", "replay"):
            subprocess.run([sys.executable, ROOT / "tests/run.py", case], check=True)
    if args.lua_only:
        return
    assets = ROOT / "assets"
    if not (assets / PAK).is_file():
        raise FileNotFoundError("Local resources required. See README.md")
    files = {}
    for file in [assets / "mod.manifest", *sorted((assets / "Localization").glob("*.pak")), assets / PAK]:
        name = file.relative_to(assets).as_posix()
        dst = DIST / "walksip" / name
        dst.parent.mkdir(parents=True, exist_ok=True)
        if name == PAK:
            with ZipFile(file) as source, ZipFile(dst, "w") as out:
                if source.namelist().count(SCRIPT) != 1:
                    raise ValueError("Expected a WalkSip PAK template")
                for entry in source.infolist():
                    out.writestr(entry, lua if entry.filename == SCRIPT else source.read(entry))
            with ZipFile(dst) as pak:
                if pak.testzip() or pak.read(SCRIPT) != lua:
                    raise ValueError("Invalid PAK")
        else:
            shutil.copyfile(file, dst)
        files[name] = dst
    if args.baseline:
        verify(files)
    with ZipFile(DIST / "WalkSip.zip", "w", ZIP_DEFLATED) as out:
        for name, file in files.items():
            out.write(file, "walksip/" + name)
    print("Built", DIST / "WalkSip.zip")


if __name__ == "__main__":
    main()
