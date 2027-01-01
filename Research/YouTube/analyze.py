"""Recompute statistics from the included public title and duration snapshot. No downloads."""
import json, re, statistics as st
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parent
pack = json.loads((root/'observations.json').read_text(encoding='utf-8'))
assert len(set(r['videoId'] for r in pack)) == len(pack) == 500
assert sorted(pack, key=lambda x: -x['views']) == pack
def summary(g):
    return dict(
        n=len(g), channels=len(set(x['channel'] for x in g)),
        medianViews=st.median(x['views'] for x in g),
        million=sum(x['views'] >= 1_000_000 for x in g),
        tenMillion=sum(x['views'] >= 10_000_000 for x in g),
        medianSeconds=st.median(x['seconds'] for x in g),
        league=sum(x['formatProxy']=='League' for x in g),
        under5min=sum(x['seconds']<300 for x in g),
        explicitLabel=sum('explicit' in x['title'].casefold() for x in g),
        terms=sum(bool(re.search(r'(?i)\b(fuck(?:ing|er|ed|s)?|shit(?:ty|s)?|pussy)\b',x['title'])) for x in g),
        shortTitle=sum(len(x['title'])<=50 for x in g))
segments={'all':pack,'top50':pack[:50],'other450':pack[50:],
          'league':[x for x in pack if x['formatProxy']=='League'],
          'theatrical':[x for x in pack if x['formatProxy']=='Theatrical']}
stats={k:summary(g) for k,g in segments.items()}
assert stats==json.loads((root/'summary.json').read_text())['stats']
print(json.dumps(stats,indent=2))
print(Counter(r['channel'] for r in pack).most_common(12))
