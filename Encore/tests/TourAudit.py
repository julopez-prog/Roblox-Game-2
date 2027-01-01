"""Check the tour contract with generated good/bad fixtures. No Studio or audio output."""
from pathlib import Path
from tempfile import NamedTemporaryFile
from xml.etree import ElementTree as ET
import subprocess

here = Path(__file__).resolve().parent
def scripts(name):
    doc = ET.parse(here.parent / (name + '.rbxlx'))
    return {(it.get('class'), it.findtext('./Properties/string[@name="Name"]')):
            it.findtext('./Properties/ProtectedString[@name="Source"]')
            for it in doc.iter('Item') if it.get('class') in ('Script','LocalScript','ModuleScript')}

base = scripts('BARBREAK-Encore')
tour = scripts('BARBREAK-Encore-Studio-Tour')
assert len(tour) == len(base) == 28 and base.keys() == tour.keys()
assert {k for k in base if tour[k] != base[k]} == {('Script','Main'),('LocalScript','Main')}
for k,source in base.items():
    assert 'StartReel' not in source and tour[k].startswith(source.strip())
server = (here / 'StageTour.luau').read_text('utf8')
assert server in tour['Script','Main']
for name in ['Listen','TourVerdict']:
    assert (here / (name+'.luau')).read_text('utf8') in tour['LocalScript','Main']
lines = server[server.index('    local lines='):server.index('    for i=1,6 do')]
fixture = '''
local R=require("../src/shared/Rules")
local T=require("../src/shared/Timeline")
local Story=require("../src/shared/Story")
local Sheet=require("../src/shared/ShotList")
local verdict=require("./TourVerdict")
''' + lines + '''
local data={runs={},hosts=12,lines=6,replies={1,2,3,4,5,6},expected=0,animations={},
    errors=0,overlaps=0,crowd={Murmur=true}}
for i,row in lines do
    local side=i%2+1
    local spec=T.compile(row[1],row[2],"scheme","tour-"..i,side,3-side)
    local take=assert(Sheet.get(spec,row[3]))
    local stage=({1,2,3,4,1,2})[i]
    local r={stage=stage,side=side,track=R.stageMusic[stage],guide=take.code,id=spec.barId,
        first=2*i-1,second=2*i,signature=take.signature,scenes={},motion=true,framed=true,
        returned=true,caption1=true,caption2=true,reaction=i,shout=i,crowdMotion=true,layer=({"Roar","Cheers","Laugh","Roar","Cheers"})[i],
        host1=.3,host2=.3,voice=.2,music=.1,musicUnderVoice=.04,effect=.1,crowd=.2,chant=.2,
        pitchHigh=1.1,pitchLow=.9}
    data.expected+=#spec.beats
    for _,page in Story.plan(spec,row[3]) do
        local id=page.object.."."..page.action
        table.insert(r.scenes,id)
        table.insert(data.animations,id)
    end
    table.insert(data.runs,r)
end
local ok,issues=verdict(data)
assert(ok=="PASS",table.concat(issues,","))
local rejected=0
local function reject(t,k,bad)
    local save=t[k]
    t[k]=bad
    local result,errors=verdict(data)
    t[k]=save
    assert(result=="CHECK" and #errors>0,tostring(k))
    rejected+=1
end
for _,r in data.runs do
    for _,key in {"host1","host2","voice","music","musicUnderVoice","effect","crowd","chant"} do
        reject(r,key,0)
    end
    for _,key in {"track","reaction","shout","scenes","motion","framed","returned","crowdMotion","guide","first"} do
        reject(r,key,if key=="scenes" then {} else nil)
    end
    reject(r,"signature",not r.signature)
    reject(r,"caption1",false)
    reject(r,"caption2",false)
    reject(r,"audioWarning","Walkout")
    reject(r,"pitchHigh",r.pitchLow)
end
reject(data.runs[6],"layer","Cheers")
reject(data,"overlaps",1)
reject(data,"errors",1)
reject(data,"audioWarnings",1)
reject(data.runs,6,nil)
print("PASS tour validation fixtures",#data.runs,"runs",data.expected,"scenes",rejected,"injected faults caught")
'''
with NamedTemporaryFile('w', dir=here, suffix='.luau', encoding='utf-8', delete=False) as f:
    f.write(fixture)
try:
    subprocess.run(['luau', f.name], check=True)
finally:
    Path(f.name).unlink()
