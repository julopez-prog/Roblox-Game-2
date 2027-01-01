import json
from pathlib import Path
from jsonschema import Draft202012Validator

folder = Path(__file__).resolve().parents[1] / "schemas"
schema = json.loads((folder / "BarAnimationSpec.schema.json").read_text(encoding="utf-8"))
Draft202012Validator.check_schema(schema)
validator = Draft202012Validator(schema)
cases = json.loads((folder / "examples.json").read_text(encoding="utf-8"))
assert len(cases) == 6
for case in cases:
    validator.validate(case)
    assert not validator.is_valid({**case, "parodySafeMode": False})
    assert sum(b["durationMs"] for b in case["beats"]) == case["durationMs"]
print("PASS six Studio exports, duration totals and unsafe-mode rejection")
