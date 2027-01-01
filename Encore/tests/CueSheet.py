"""Export the runtime Story mapping in the same order as the bank audit."""
import csv, subprocess, sys
from pathlib import Path
from tempfile import NamedTemporaryFile
folder=Path(__file__).resolve().parent
source=(folder/'Story.luau').read_text(encoding='utf-8')
# Finish before reporting extra substitution fixtures. Export every checked clause.
source=source.split('local function size(')[0].replace('    count+=1','''    count+=1
    local cues={}
    for _,p in ipairs(pages) do
        assert(p.explicit)
        table.insert(cues,p.word)
        table.insert(cues,p.object)
        table.insert(cues,p.action)
    end
    print(line.culture or 0,line.text,table.unpack(cues))''')
with NamedTemporaryFile(mode='w',encoding='utf-8',suffix='.luau',dir=folder,delete=False) as tmp:
    tmp.write(source)
try:
    data=subprocess.check_output([sys.argv[1] if len(sys.argv)>1 else "luau",tmp.name],encoding='utf-8')
finally:
    Path(tmp.name).unlink()
rows=[row.split('\t') for row in data.splitlines()]
assert len(rows)==10676 and sum((len(row)-2)//3 for row in rows)==21917
destination=folder.parents[1]/'Research'/'Culture'/'Choreography.csv'
maximum=max(len(row) for row in rows)
with destination.open('w',encoding='utf-8-sig',newline='') as dst:
    writer=csv.writer(dst)
    writer.writerow(['Remix ID (0 for core)','Bar']+[f'{key} {i+1}' for i in range((maximum-2)//3) for key in ('Clause','Model','Action')])
    for row in rows:
        writer.writerow(row+['']*(maximum-len(row)))
print('Verified',len(rows),'rows and wrote',destination.name)
