"""Verify actual client captures. This script never launches a Roblox process."""
from pathlib import Path
import json
import statistics
import sys

TRACKS = ("Turnstile", "Skyline", "RoundhouseMenu", "AfterHours")
CHANNELS = ("voice", "music", "chant", "fx")
PAIRED_FIELDS = ("guide", "side", "mode", "cues", "reply", "expected", "rendered")


def validate(test):
    problems = []
    offsets = []
    replies = set()
    summary = []

    def check(ok, message):
        if not ok:
            problems.append(message)

    clients = test.get("clients", [])
    if test.get("reason") != "complete" or test.get("connected") != 2:
        raise ValueError(f"Session ended with {test.get('reason')}, {test.get('connected')} clients")
    if len(clients) != 2 or clients[0]["id"] == clients[1]["id"]:
        raise ValueError("Expected two distinct clients")
    if any(len(c["venues"]) != 4 for c in clients):
        raise ValueError("Incomplete venue reports")

    for i, track in enumerate(TRACKS, 1):
        first, second = (c["venues"][i-1] for c in clients)
        tag = f"Stage {i}"
        check(first.get("winner") == second.get("winner") in (0, 1, 2), tag+" verdict")
        votes = [1, 0] if i == 4 else [0, 0]
        check(first.get("votes") == second.get("votes") == votes, tag+" votes")
        sides = (first.get("side"), second.get("side"))
        check(sides == (1, 0) if i == 4 else set(sides) == {1, 2}, tag+" roles")
        for j, view in enumerate((first, second), 1):
            prefix = f"{tag}, client {j}"
            check((view["role"], view["stage"], view["track"]) == (j, i, track), prefix+" routing")
            check(view["errors"] == 0, prefix+" errors")
            check(view["warnings"] == 0, prefix+" sound or rate warnings")
            if i == 1:
                check(view.get("recheck"), prefix+" R07554 speech regression")
            for k in (1, 2):
                check(view.get(f"intro{k}", 0) > 10 and view.get(f"caption{k}"), prefix+f" intro {k}")
            bars = view["bars"]
            check(len(bars) == 12, prefix+" incomplete match")
            check({b.get("mode") for b in bars} == {1, 2, 3, 4, 5}, prefix+" animation style coverage")
            check({b.get("side") for b in bars} == {1, 2}, prefix+" speaker coverage")
            for n, bar in enumerate(bars, 1):
                label = prefix+f", turn {n}"
                check(bar.get("guide") and bar.get("mode") in range(1, 6), label+" guide")
                times, cues = bar["ms"], bar["cues"]
                check(bar["expected"] == len(cues) == len(times) > 0 and not bar.get("wrongScene"), label+" cues")
                check(all(x < y for x, y in zip(times, times[1:])), label+" out-of-order onsets")
                check(bar["rendered"] == (1 << bar["expected"])-1, label+" performer motion or framing")
                check(bar.get("back") and bar.get("crowd"), label+" camera return or crowd motion")
                check(not bar.get("overlap"), label+" voice over crowd")
                check(not bar.get("adLib"), label+" alternate line")
                reply = bar.get("reply")
                check(reply in range(1, 7) and (reply == 6) == (i == 4 and n == 4), label+" reply")
                replies.add(reply)
                for key in CHANNELS:
                    check(bar.get(key, 0) > 10, label+" "+key)
            peaks = [min((b.get(k, 0) for b in bars), default=0) for k in CHANNELS]
            count = sum(len(b["cues"]) for b in bars)
            summary.append(f"{prefix} {track}, {len(bars)} bars, {count} cues, minimum peaks {peaks}")

        for n, (a, b) in enumerate(zip(first["bars"], second["bars"]), 1):
            for key in PAIRED_FIELDS:
                check(a.get(key) == b.get(key), f"{tag}, turn {n} mismatched {key}")
            offsets.extend(abs(x-y) for x, y in zip(a["ms"], b["ms"]))

    check(replies == set(range(1, 7)), "Incomplete crowd response coverage")
    if problems:
        raise ValueError("\n".join(problems))
    offsets.sort()
    p95 = offsets[(95*len(offsets)-1)//100]
    summary.append(f"{len(offsets)} paired cue onsets. Median / p95 / max client difference (ms) "
                   f"{statistics.median(offsets)} / {p95} / {offsets[-1]}")
    return summary


if __name__ == "__main__":
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("LivePair.json")
    try:
        print(*validate(json.loads(src.read_text("utf-8-sig"))), sep="\n")
    except (KeyError, TypeError, ValueError) as error:
        sys.exit(f"CHECK {error}")
    print("PASS 2 clients, 4 matches, 48 turns on each client")
