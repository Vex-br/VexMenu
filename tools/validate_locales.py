"""Validate Kerosene locale files. Written by xuanwoa (https://github.com/xuanwoa), pull request #15.

Usage: python tools/validate_locales.py [locale-directory]
"""
from pathlib import Path
import re
import sys

# A literal percent followed by a word beginning with a conversion letter (for example
# "100% is") is not a printf placeholder. The source uses the common numeric flags, so
# omitting the space flag also avoids treating that prose as "% i".
FORMAT = re.compile(r"%(?:%|[-+#0]*\d*(?:\.\d+)?(?:ll|l|z)?[diuoxXfFeEgGcs])")


PERCENT_N = re.compile(r"%%|(%[-+ #0-9.*hlLzjtI]*n)")


def has_percent_n(value):
    return any(match.group(1) for match in PERCENT_N.finditer(value))


def read(path: Path):
    values = {}
    duplicates = []
    for line_no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith(("#", ";", "[")):
            continue
        if "=" not in raw:
            continue
        key, value = raw.split("=", 1)
        key = key.strip()
        if key in values:
            duplicates.append((key, line_no))
        values[key] = value
    return values, duplicates


def main() -> int:
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parents[1] / "data" / "locales"
    english, en_dupes = read(folder / "en-US.ini")
    errors = [f"duplicate English key: {key} (line {line})" for key, line in en_dupes]
    for name in ("zh-CN.ini", "pt-BR.ini"):
        values, duplicates = read(folder / name)
        errors.extend(f"duplicate {name} key: {key} (line {line})" for key, line in duplicates)
        complete = name == "pt-BR.ini"
        if complete:
            errors.extend(f"missing {name} key: {key}" for key in sorted(english.keys() - values.keys()))
            errors.extend(f"unknown {name} key: {key}" for key in sorted(values.keys() - english.keys()))
        for key, source in english.items():
            if key not in values or (not complete and not key.startswith("text.")):
                continue
            target = values[key]
            if complete and (not target.strip() or "\x00" in target or "\ufffd" in target):
                errors.append(f"invalid value in {name}: {key}")
            if FORMAT.findall(source) != FORMAT.findall(target) or has_percent_n(target):
                errors.append(f"format mismatch in {name}: {source!r} -> {target!r}")
    if errors:
        for error in errors:
            print(error, file=sys.stderr)
        return 1
    print(f"OK: {len(english)} English keys; locale files have valid format placeholders")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
