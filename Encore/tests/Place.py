"""Check the saved Studio place against the sources without starting a client."""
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
    assert ']]>' not in source, f"Studio would truncate {name} at a split CDATA boundary"
    assert not any(marker in source for marker in ("PairCheck","StartReel","ExecuteMultiplayerTestAsync")), name
    filename = name + suffixes[kind] + ".luau"
    matches = [path for path in expected if path.name == filename]
    assert len(matches) == 1, filename
    path = matches[0]
    assert path not in seen, filename
    assert source.strip() == path.read_text(encoding="utf-8-sig").strip(), filename
    seen.add(path)
assert seen == expected and len(seen) == 28, expected - seen
for name,container in [('ShotList','ReplicatedStorage'),('Cinema','StarterPlayer')]:
    parent=xml.find(f'.//Item[@class="{container}"]')
    assert any(item.findtext('./Properties/string[@name="Name"]')==name for item in parent.iter('Item')),name
print(f"PASS {len(seen)} matching scripts in the saved place")
