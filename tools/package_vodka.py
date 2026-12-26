
"""Assemble the manual Vodka release in the versions directory, outside all installations."""

import argparse
from hashlib import sha256
from pathlib import Path
import stat
import zipfile

ROOT = Path(__file__).resolve().parents[1]
OFFICIAL_SHA256 = "480609eb6048bfa68319c38ed4b0310e8ff0346d68ae27d82520bc67fb3f90bc"
OFFICIAL_SOURCE = "https://github.com/ACDevkit/Kerosene/releases/tag/v0.15.0-alpha"
VERSION = "0.15.0-alpha"
PRIVATE = {"settings.ini", "favorites.txt", "outfits.ini", "bodyshape.ini", "state.ini", "bookmarks.txt", "loadouts.txt",
           "keybinds.ini", "saved_npcs.ini", "saved_looks.ini", "vehicles_saved.ini", "wear_look.ini"}

def digest(data):
    return sha256(data).hexdigest()

def checked(path, root):
    if not path.is_relative_to(root) or path.resolve() != path:
        raise ValueError(f"Untrusted path: {path}")
    for part in (path, *path.parents):
        if part.exists() and getattr(part.lstat(), "st_file_attributes", 0) & getattr(stat, "FILE_ATTRIBUTE_REPARSE_POINT", 0):
            raise ValueError(f"Redirected path: {part}")
    return path

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("official_zip", type=Path)
    parser.add_argument("--out-dir", type=Path, help="existing destination next to the official archive or in a subfolder")
    args = parser.parse_args()
    versions = args.official_zip.absolute().parent
    checked(versions, versions)
    source = checked(args.official_zip.absolute(), versions)
    if digest(source.read_bytes()) != OFFICIAL_SHA256:
        raise ValueError("Unexpected SHA-256 for the upstream LARP package")
    output = checked(args.out_dir.absolute(), versions) if args.out_dir else versions
    if not output.is_dir():
        raise ValueError("Output directory does not exist")
    folder = checked(output / f"VexMenu-{VERSION}", output)
    archive = checked(output / f"VexMenu-{VERSION}-vodka.zip", output)
    if folder.exists() or archive.exists():
        raise FileExistsError("Release outputs already exist")
    build = (ROOT / "build/VexMenu.asi").read_bytes()
    if not build.startswith(b"MZ") or f"VEXMENU-VERSION:{VERSION}:".encode() not in build:
        raise ValueError("Build the matching VexMenu Release x64 first")
    files = {
        "mods/VexMenu.asi": build,
        "LICENSE": (ROOT / "LICENSE").read_bytes(),
        "README.md": (ROOT / "README.md").read_bytes().replace(b"(data/banner.png)", b"(mods/VexMenu/banner.png)")
            .replace(b"(release/INSTALL-vodka.md)", b"(INSTALL-vodka.md)")
            .replace(b"(release/THIRD-PARTY.txt)", b"(licenses/THIRD-PARTY.txt)"),
        "CHANGELOG.md": (ROOT / "CHANGELOG.md").read_bytes(),
        "INSTALL-vodka.md": (ROOT / "release/INSTALL-vodka.md").read_bytes(),
        "licenses/THIRD-PARTY.txt": (ROOT / "release/THIRD-PARTY.txt").read_bytes(),
    }
    # The README shares its checked-in screenshot with the GitHub page.
    screenshot = Path("docs/images/vexmenu-0.11.0-vodka.png")
    if (ROOT / screenshot).is_file():
        files[screenshot.as_posix()] = checked(ROOT / screenshot, ROOT).read_bytes()
    with zipfile.ZipFile(source) as upstream:
        for in_zip, destination in {
            "bin/xinput1_4.dll": "xinput1_4.dll",
            "mods/ViceHook.dll": "mods/ViceHook.dll",
            "licenses/ViceHook-LICENSE.txt": "licenses/ViceHook-LICENSE.txt",
            "licenses/ViceHook-NOTICE.md": "licenses/ViceHook-NOTICE.md",
        }.items():
            files[destination] = upstream.read(in_zip)

    data = ROOT / "data"
    shipped = ("locales", "pricedown", "themes", "titles", "xmas", "vehicle_previews")
    top = {"banner.png", "locations.txt", "peds.txt", "scenarios.txt", "vehicles.txt", "weapons.txt", "vehicle_parts.txt", "vehicle_model_parts.txt", "objects.txt", "items.txt", "locations_surveyed.txt"}
    for path in sorted(data.rglob("*")):
        checked(path, data)
        if not path.is_file():
            continue
        rel = path.relative_to(data)
        if rel.name.lower() in PRIVATE or path.suffix.lower() not in {".png", ".txt", ".ini", ".gif", ".ttf", ".jpg", ".webp", ".json"}:
            raise ValueError(f"Unexpected data file: {rel}")
        if len(rel.parts) == 1:
            if rel.name not in top:
                raise ValueError(f"Unexpected root data file: {rel}")
        elif rel.parts[0] not in shipped:
            raise ValueError(f"Unexpected data directory: {rel}")
        files["mods/VexMenu/" + rel.as_posix()] = path.read_bytes()

    files["PROVENIENCIA.txt"] = ("\n".join((
        f"VexMenu {VERSION}. Release x64 compilada localmente.",
        "Base do Kerosene: d1bac5431bc6fce2d0a369a011ee87c4ebad871a.",
        f"Release original: {OFFICIAL_SOURCE}",
        f"SHA-256 ZIP oficial LARP: {OFFICIAL_SHA256}",
        "xinput1_4.dll: bin/xinput1_4.dll no ZIP oficial.",
        "mods/ViceHook.dll: mods/ViceHook.dll no ZIP oficial (ViceHook 0.33.0).",
        "O pacote do Vodka usa a SDL3 fornecida pelo próprio Vodka.",
        "",
    ))).encode("utf-8")
    if len({key.casefold() for key in files}) != len(files):
        raise ValueError("Duplicate output paths")
    files["SHA256SUMS.txt"] = "".join(f"{digest(content)}  {name}\n" for name, content in
                                     sorted(files.items())).encode("ascii")
    folder.mkdir()
    for name, content in files.items():
        path = checked(folder / name, folder)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(content)
    with zipfile.ZipFile(archive, mode="x", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as out:
        for name in sorted(files):
            out.write(folder / name, name)
    with zipfile.ZipFile(archive) as out:
        if out.testzip() or sorted(out.namelist()) != sorted(files):
            raise ValueError("ZIP structure or CRC check failed")
        for name, content in files.items():
            if digest(out.read(name)) != digest(content) or digest((folder / name).read_bytes()) != digest(content):
                raise ValueError(f"SHA-256 mismatch: {name}")
    print(f"{len(files)} files validated, including every member's SHA-256.")
    print(f"{digest(archive.read_bytes())}  {archive}")
    for name in ("mods/VexMenu.asi", "mods/ViceHook.dll", "xinput1_4.dll"):
        print(digest(files[name]), name)

if __name__ == "__main__":
    main()
