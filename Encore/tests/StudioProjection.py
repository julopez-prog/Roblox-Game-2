"""Emit an isolated Studio value-type test for the full set library and both lenses."""
from pathlib import Path
import sys,subprocess,json
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'design'))
from book_data import rows
source=subprocess.check_output([sys.executable,'-X','utf8',here/'StudioFrames.py'],encoding='utf-8').split('for i=1,4 do\n    v.venue=i')[0]
chosen=[]
for slot in range(123):
    pool=[r for r in rows if (r.slot if r.source=='remix' else 100+r.top)==slot]
    for gold in (False,True):
        choices=[r for r in pool if (r.leg if gold else r.mode=='SET')]
        if not choices:continue
        r=choices[(slot*13+(slot%10)*8)%len(choices)]
        chosen.append([r.bar,5 if gold else int(r.tiers[0]),r.num if r.source=='remix' else 0,r.code])
source+='local samples={\n'+',\n'.join('{'+','.join(json.dumps(x) for x in row)+'}' for row in chosen)+'}\n'
source+="""
local worst,off,blocked,subjects=0,0,0,0
local issues={}
local function test(pos,code)
    local pt=cam.CFrame:PointToObjectSpace(pos)
    local hh=-pt.Z*math.tan(math.rad(cam.FieldOfView)*.5)
    assert(hh>0,code)
    local x=math.abs(pt.X)/(hh*cam.ViewportSize.X/cam.ViewportSize.Y)
    local y=math.abs(pt.Y)/hh
    subjects+=1
    worst=math.max(x,y,worst)
    if x>=1 or y>=1 then off+=1 end
    for j=1,v.fx.n do
        local item=v.fx.pool[j]
        if item.Transparency>.4 or item.Size.Magnitude<.68 then continue end
        local start=item.CFrame:PointToObjectSpace(cam.CFrame.Position)
        local finish=item.CFrame:PointToObjectSpace(pos)
        local direction=finish-start
        if math.abs(direction.X)<.0001 or math.abs(direction.Y)<.0001 or math.abs(direction.Z)<.0001 then continue end
        local r=item.Size/2
        local m=(-r-start)/direction
        local n=(r-start)/direction
        local lo=m:Min(n)
        local hi=m:Max(n)
        if math.max(0,lo.X,lo.Y,lo.Z)<math.min(1,hi.X,hi.Y,hi.Z) then
            blocked+=1
            if #issues<8 then table.insert(issues,code.."@"..j) end
            break
        end
    end
end
v.venue=1
root.Position=Vector3.new(0,4,-45)
v.s={phase="Drop",tempo=0,started=0,side=0,fighters={{entry=1},{entry=2}}}
for n,row in samples do
    local spec=T.compile(row[1],row[2],"scheme",row[4],1,2)
    for mode=1,2 do
        v.low=mode==2
        cam.ViewportSize=mode==1 and Vector2.new(1600,900) or Vector2.new(390,844)
        gui.roam=mode==2
        gui.preview=gui.roam and v.s or nil
        v:bar({spec=spec,at=1,side=mode,culture=row[3]>0 and row[3] or nil})
        assert(attrs.GuideId==row[4],row[4])
        for _,f in {.12,.38,.64,.91} do
            now=1+f*spec.durationMs/1000
            tick()
            assert(cam.CFrame.Y>100 and gui.slate.Visible and v.wasCut,row[4])
            for _,rig in v.rigs do test(rig.mouth.CFrame.Position+Vector3.new(0,.45,0),row[4]) end
        end
    end
end
assert(#samples==245 and off==0 and blocked==0,"Check face framing "..table.concat(issues," "))
return string.format("frames %d, sets %d, subjects %d, offscreen %d, worst %.3f, foreground intersections %d, peak %d, samples %s",frames,#samples,subjects,off,worst,blocked,peak,table.concat(issues," "))
"""
assert 'require(' not in source and 'game.' not in source and 'game:' not in source
print(source)
