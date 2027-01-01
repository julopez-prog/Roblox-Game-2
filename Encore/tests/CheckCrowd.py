"""Validate a StudioTestService report saved by the crowd driver."""
import json, sys
from pathlib import Path
path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("Crowd.json")
result = json.loads(path.read_text(encoding="utf-8-sig"))
assert result["reason"] == "verdict" and result["ready"] >= 4
assert set(result["clients"]) == {str(i+1) for i in range(result["ready"])}
for key, client in sorted(result["clients"].items()):
    assert client["role"] == int(key)
    assert client["bars"] == client["voices"] == client["chants"] == client["replies"] == 12
    assert client["host1"] and client["host2"] and client["intro1"] and client["intro2"]
    assert client["front"] and client["boo"] == [4] and not client["missing"]
    assert client["expected"] == client["shown"] and client["expected"] >= 24
    assert client["score"] == 2 and client["votes"] == [0,result["ready"]-2]
    assert client["case1"] == "door.erase" and client["case2"] == "bin.deny" and client["case3"] == "crowd.rise"
    assert client["music"] > 0 and client["meter"] > 0 and client["errors"] == 0 and client["rateWarnings"] == 0
    assert client["faces"]>=result["ready"]-2 and client["signal"]>0
    print(f"PASS client {key} / {client['shown']} visual cues / {client['voices']} bars / {client['chants']} reactions / {client['meter']}/{client['frames']} nonzero RMS")
