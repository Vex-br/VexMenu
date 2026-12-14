"""Run with python tests/ptbr/check.py from any directory."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from validate_locales import FORMAT, read


def key(text):
    value = 14695981039346656037
    for byte in text.encode("utf-8"):
        value = (value ^ byte) * 1099511628211 & 0xffffffffffffffff
    return f"text.{value:016X}"


en, en_duplicates = read(ROOT / "data/locales/en-US.ini")
pt, pt_duplicates = read(ROOT / "data/locales/pt-BR.ini")
assert not en_duplicates and not pt_duplicates
assert en.keys() == pt.keys(), en.keys() ^ pt.keys()
for name, value in pt.items():
    assert value.strip() and not any(x in value for x in ("\0", "\ufffd", "Ã§", "Ã£")), name
    assert FORMAT.findall(en[name]) == FORMAT.findall(value), name
for original, translated in {
    "Look %d": "Visual %d", "Next Look": "Próximo visual",
    "Wheels & Tires": "Rodas e pneus", "Airport Bus": "Ônibus do aeroporto",
    "Vented Hood": "Capô ventilado", "Wear Lock": "Travar desgaste",
    "Plate Text 10": "Texto da placa 10",
}.items():
    assert pt.get(key(original)) == translated, (original, pt.get(key(original)))
assert pt["name.vehicle.comet7"] == "Comet S2"
assert not any("scenario " in v for k, v in pt.items() if k.startswith("name.animation."))
for line in (ROOT / "data/vehicle_parts.txt").read_text(encoding="utf-8").splitlines():
    if line.startswith("S|"):
        for label in line.split("|")[2:]:
            assert key(label) in pt, label
print(f"OK: {len(pt)} chaves, formatos e nomes da interface em PT-BR")
