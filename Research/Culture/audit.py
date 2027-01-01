"""Verify frozen study totals and regenerate the banks in memory from the playable source."""
from pathlib import Path
from collections import Counter
import csv, io, json, statistics, re, subprocess, sys

root = Path(__file__).resolve().parent
tests = root.parents[1] / 'Encore' / 'tests'
def read(name):
    with (root/name).open(encoding="utf-8-sig", newline="") as src:
        return list(csv.reader(src))[1:]
def generate(name):
    command = [sys.argv[1] if len(sys.argv)>1 else "luau", str(tests/name)]
    return list(csv.reader(io.StringIO(subprocess.check_output(command, encoding='utf-8')), delimiter="\t"))
categories = ['Places','People','Animals','Objects','Online']
data = read('Pageviews.csv')
assert len(data)==100 and all(len(row)==17 for row in data)
assert sum(int(row[3]) for row in data)==133889674
for row in data:
    assert sum(map(int,row[4:16]))==int(row[3])
for category in categories:
    values = [int(row[3]) for row in data if row[1]==category]
    assert len(values)==20
    print(category, statistics.median(values), max(values))
bank=generate("Dialogue.luau")
remix=generate("Culture.luau")
for row in remix:
    row[2]=categories[int(row[2])-1]
    assert data[int(row[1])-1][1]==row[2]
assert remix==read("Remix.csv") and bank==read("OriginalBank.csv")
words = [len(row[3].split()) for row in remix]
all_text = [row[3] for row in remix]+[row[-1] for row in bank]
summ = dict(distinct=len(set(all_text)), core=len(bank), remix=len(remix),
            maxChars=max(len(row[3]) for row in remix), maxWords=max(words), minWords=min(words),
            median=statistics.median(words), props=len(set(row[4] for row in remix)),
            mood=Counter(row[5] for row in remix), moves=Counter(m for row in remix for m in row[6:]),
            matches=sum(bool(re.search(r"\b(fuck\w*|shit\w*|pussy\w*|shet)\b",s,re.I)) for s in all_text),
            clip=sum(7<=n<=15 for n in words))
assert summ==json.loads((root/'Summary.json').read_text())
print("PASS",summ)
