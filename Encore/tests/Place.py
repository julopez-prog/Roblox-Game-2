"""Check the saved Studio place against the 26 sources without starting a client."""
from pathlib import Path
import xml.etree.ElementTree as ET

base = Path(__file__).resolve().parents[1]
xml = ET.parse(base / "BARBREAK-Encore.rbxlx")
expected = set((base / "src").rglob("*.luau"))
seen = set()
suffixes = {"Script": ".server", "LocalScript": ".client", "ModuleScript": ""}
for item in xml.iter("Item"):
    kind = item.attrib["class"]
    if kind not in suffixes:
        continue
    props = item.find("Properties")
    name = props.find("*[@name='Name']").text
    source = props.find("*[@name='Source']").text
    filename = name + suffixes[kind] + ".luau"
    matches = [path for path in expected if path.name == filename]
    assert len(matches) == 1, filename
    path = matches[0]
    assert path not in seen, filename
    assert source.strip() == path.read_text(encoding="utf-8-sig").strip(), filename
    seen.add(path)
assert seen == expected and len(seen) == 26, expected - seen
print("PASS 26 matching scripts in the saved place")
