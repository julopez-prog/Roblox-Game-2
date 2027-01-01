"""Analyze the ranked public records. No network requests or media playback."""
import csv, statistics as st
from pathlib import Path
folder=Path(__file__).resolve().parent
rows=list(csv.DictReader((folder/'battles.csv').open(encoding='utf-8-sig')))
assert len(set(r['videoId'] for r in rows)) == len(rows) == 1000
for i,r in enumerate(rows):
    r['seconds'],r['views']=int(r['seconds']),int(r['views'])
    assert i==0 or rows[i-1]['views']>=r['views']
league=[r for r in rows if r['formatProxy']=='League']
groups={'All':rows, 'Top 100':rows[:100], 'Other 900':rows[100:],
        'League':league,'League top 100':league[:100],'League remainder':league[100:],
        'Theatrical':[r for r in rows if r['formatProxy']=='Theatrical']}
for channel in sorted({r['channel'] for r in rows}):
    groups[channel]=[r for r in rows if r['channel']==channel]
with (folder/'summary.csv').open('w',newline='',encoding='utf-8') as f:
    w=csv.writer(f)
    w.writerow(['sample','count','channels','medianViews','millionPlus','medianSeconds','under5min','over20min','totalSeconds','totalViews'])
    for name,items in groups.items():
        vs=[r['views'] for r in items]
        ts=[r['seconds'] for r in items]
        values=[name,len(items),len(set(r['channel'] for r in items)),st.median(vs),sum(v>=1000000 for v in vs),st.median(ts),sum(t<300 for t in ts),sum(t>1200 for t in ts),sum(ts),sum(vs)]
        w.writerow(values)
        if name in list(groups)[:7]: print(*values)
