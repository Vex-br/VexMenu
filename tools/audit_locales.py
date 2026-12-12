"""Report C++ strings on common UI paths that are absent from the locale reference.

Usage: python tools/audit_locales.py
Computed labels, UI lists assembled at runtime and add-on-provided text also need review.
"""
import json
from pathlib import Path
import re

from validate_locales import read

ROOT = Path(__file__).resolve().parents[1]
TOKEN = re.compile(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|\w+|::|[^\s]', re.S)
CALLS = {
    "action": {0, 1}, "toggle": {0, 2}, "integer": {0, 6}, "real": {0, 6}, "list": {0, 3},
    "link": {0, 2}, "info": {0, 1}, "create": {0}, "tr": {0}, "textInput": {0},
    "notify": {0}, "toast": {0}, "fmt": {0}, "text": {0}, "textShadow": {0}, "showNotification": {0},
}
NAMESPACES = {"ui", "i18n", "util"}



# Internal diagnostics, serialization formats, measurement units and the wordmark retain their source text.
UNLOCALIZED_PATHS = {"src/lab.cpp", "src/selftest.cpp"}
UNLOCALIZED_VALUES = {
    ' other:%d',
    '%.1f km',
    '%016llX.%d',
    '%016llX:%016llX',
    '%016llX:%08X',
    '%016llX|',
    '%d / %d / %zu',
    '%d / %zu',
    '%lu',
    '%s (had it before: %s) %s',
    '%s%s [%s, class %d]',
    '%s%zu:%08X',
    '%s_original',
    '%s_story',
    '%slive:%08X',
    '%s|%s|0x%016llX',
    '%zu',
    '%zu / %d',
    ", mission-entity flag %d, VexMenu's %d",
    '0x%016llX',
    '0x%08X',
    '; %zu obstacles',
    '; road node %s (%.1f, %.1f, %.1f) heading %.3f, %.1f m away',
    '; spot (%.1f, %.1f, %.1f) heading %.3f, %.1f m from you',
    'Captured|%s|0x%016llX|%s\n',
    'VEXMENU',
    'carry: inventory %08X long %d, hand %d, third %d',
    'carry: no limits read (%s)',
    'vexmenu',
    'look:%d',
    'not done after %d frames',
    'npc.%d',
    'preset=0x%08X',
    'pricedown\\%c_%03d.png',
    'returned %d',
    'slot.%d',
    'status %u',
    'tpcheck "%s": %d checked: %d landed (%d in water), %d no ground, %d sank; average %d ms, slowest %d ms (%s)',
    'vplace %s: %.2f x %.2f m',
}


def text_key(value):
    h = 14695981039346656037
    for byte in value.encode("utf-8"):
        h = ((h ^ byte) * 1099511628211) & 0xFFFFFFFFFFFFFFFF
    return f"text.{h:016X}"


def arguments(tokens, start, limit):
    pending = []
    depth = 0
    for match in tokens[start:]:
        token = match.group()
        if token in ("(", "[", "{"):
            depth += 1
        if token in (")", "]", "}"):
            if depth == 0:
                yield pending
                return
            depth -= 1
        if token == "," and depth == 0:
            yield pending
            pending = []
            limit -= 1
            if limit == 0:
                return
        else:
            pending.append(match)


def literals(arg):
    # Adjacent C++ literals form one string. Branches of a conditional are distinct.
    if any(m.group() in ("(", "{") for m in arg):
        return
    runs = []
    for match in arg:
        if match.group().startswith('"'):
            runs.append(match)
        elif runs:
            yield combine(runs)
            runs = []
    if runs:
        yield combine(runs)


def combine(matches):
    def decode(match):
        raw = match.group().replace(r"\'", "'")
        def utf8_escape(value):
            data = bytes.fromhex(value.group().replace(r"\x", ""))
            return json.dumps(data.decode("utf-8", errors="replace"))[1:-1]
        raw = re.sub(r"(?<!\\)(?:\\x[0-9a-fA-F]{2})+", utf8_escape, raw)
        return json.loads(raw)

    return matches[0].start(), "".join(decode(m) for m in matches)


def scan(source):
    tokens = [m for m in TOKEN.finditer(source) if not m.group().startswith(("//", "/*"))]
    for i, match in enumerate(tokens[:-1]):
        name = match.group()
        if name not in CALLS or tokens[i + 1].group() != "(":
            continue
        prev = tokens[i - 1].group() if i else ""
        if name in {"action", "toggle", "integer", "real", "list", "link", "info"} and prev != ".":
            continue
        if name in {"create", "tr", "textInput", "notify", "toast", "fmt"}:
            if i < 2 or prev != "::" or tokens[i - 2].group() not in NAMESPACES:
                continue
        for index, arg in enumerate(arguments(tokens, i + 2, max(CALLS[name]) + 1)):
            if index not in CALLS[name]:
                continue
            for offset, value in literals(arg):
                if re.search(r"[^\W\d_]{2}", value) and value.strip():
                    if name == "fmt" and re.search(r"\\\\|\\n|\\r", value):
                        continue  # Mostly file paths and data serialization. Review these call sites separately.
                    yield source.count("\n", 0, offset) + 1, name, value


def missing(root=ROOT):
    english, _ = read(root / "data/locales/en-US.ini")
    for path in sorted((root / "src").glob("*.cpp")):
        relative = path.relative_to(root).as_posix()
        if relative in UNLOCALIZED_PATHS:
            continue
        for line, callee, value in scan(path.read_text(encoding="utf-8")):
            if value not in UNLOCALIZED_VALUES and text_key(value) not in english:
                yield relative, line, callee, value


def main():
    findings = list(missing())
    for path, line, callee, value in findings:
        print(f"{path}:{line}: {callee}: {value!r}")
    print(f"{len(findings)} candidate(s) for review")
    return bool(findings)


if __name__ == "__main__":
    raise SystemExit(main())
