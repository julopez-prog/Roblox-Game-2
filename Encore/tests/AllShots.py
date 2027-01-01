"""Sample each regular and signature take from the book through the runtime renderer.
Scalar transform fingerprints here, native 3D camera and poses in StudioFrames.py.
"""
from pathlib import Path
import sys, subprocess, tempfile,json
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'design'))
from book_data import rows,note
def module(n,file):
    code=(root/f'src/client/{file}.luau').read_text('utf8').replace('local Art=require(script.Parent.Illustrate)','')
    return f"local {n}=(function()\n{code}\nend)()\n"
source="""
local function point(x,y,z) return 1+(x or 0)*.02+(y or 0)*.003+(z or 0)*.0004 end
local CFrame={new=point,Angles=point}
local Vector3={new=point}
local Enum={PartType={Ball=1,Cylinder=2,Block=3}}
local Story=require("../src/shared/Story")
local T=require("../src/shared/Timeline")
local Sheet=require("../src/shared/ShotList")
"""
source+=module('Art','Illustrate')+module('E','Effects')+module('Film','Cinema')
source+="""
local draws,frames,total,max,id,clipped,lowPeak=0,0,0,0,"",0,0
local function draw(self,cf,x,y,z,color)
    assert(cf==cf and x>=0 and y>=0 and z>=0 and #color==6)
    self.n+=1
    draws+=1
    self.fp+=cf*x*y*z*self.n
end
local fx=setmetatable({draw=draw},{__index=E})
local modes={0,0,0,0,0}
local ids={}
local function run(line,remix,code,tier,mode,voice,sound,reply)
    local spec=T.compile(line,tier,"scheme",code,1,2)
    local pages=Story.plan(spec,remix)
    local take=Sheet.get(spec,remix)
    assert(take and take.code==code and take.mode==mode,code.." "..spec.text)
    take.sofa=Story.inLounge(spec)
    assert(take.voice==voice and Sheet.sounds[take.sound]==sound and Sheet.replies[take.room]==reply,code)
    modes[mode]+=1
    total+=1
    local signature=""
    for k,page in pages do
        assert(page.explicit,code)
        local beat=spec.beats[k]
        for _,u in {.16,.59,.86,.44} do
            local low=u==.44
            fx.n,fx.fp=0,0
            local time=(beat.startMs+u*beat.durationMs)/spec.durationMs
            local eye,look=Film.frame(fx,1,take,page,k,#pages,time,u,low and 2 or 1,{1,1},{{},{}},{5,5},low)
            if mode==2 and u*beat.durationMs>=240 then fx:venue(1,4,.7) end
            assert(eye==eye and look==look and fx.n>0,code)
            if fx.n>max then max,id=fx.n,code end
            if low then lowPeak=math.max(lowPeak,fx.n) end
            if fx.n>200 then clipped+=1 end
            signature..=string.format("%.7f/",fx.fp)
            frames+=1
        end
    end
    if ids[signature] then print("REPEAT",code,ids[signature]) end
    ids[signature]=code
end
"""
from book_data import mood
data=[]
for row in rows:
    _,_,feel,word,sound,reply=note(row)
    for tier in sorted(set([int(row.tiers[0])]+([5] if row.leg else []))):
        mode=5 if tier==5 else ['SET','STAGE','CROWD','BLOOPER'].index(row.mode)+1
        data.append([row.bar,row.num if row.source=='remix' else 0,row.code,tier,mode,mood.index(feel)+1,sound,reply])
# Use text chunks to avoid hitting the Luau constant limit.
for j in range(0,len(data),500):
    source+='for row in ([==[\n'+'\n'.join('\t'.join(map(str,x)) for x in data[j:j+500])+r'''
]==]):gmatch("[^\n]+") do
    local x=string.split(row,"\t")
    run(x[1],x[2]~="0" and tonumber(x[2]) or nil,x[3],tonumber(x[4]),tonumber(x[5]),tonumber(x[6]),x[7],x[8])
end
'''
source+="""
local distinct=0
for _ in ids do distinct+=1 end
print("takes",total,"frames",frames,"draws",draws,"distinct",distinct,"peak",max,id,"low",lowPeak,"over budget",clipped)
assert(table.concat(modes,",")=="9737,802,573,344,10052")
assert(total==21508 and distinct==total and clipped==0)
"""
with tempfile.NamedTemporaryFile('w',dir=root/'tests',suffix='.luau',encoding='utf-8',delete=False) as f:
    f.write(source)
try:
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',f.name],check=True)
finally:
    Path(f.name).unlink()
