"""Run every selectable cue through the production geometry code with a transform recorder."""
from pathlib import Path
from tempfile import NamedTemporaryFile
import sys, subprocess
base=Path(__file__).resolve().parents[1]
engine=(base/'src/client/Illustrate.luau').read_text(encoding='utf-8')
test=(base/'tests/Story.luau').read_text(encoding='utf-8')
prefix="""
-- Scalar fingerprints capture ordered control points and rotations. Studio tests the final projection.
local function point(x,y,z) return 1+(x or 0)*.02+(y or 0)*.003+(z or 0)*.0004 end
local CFrame={new=point,Angles=point}
local Vector3={new=point}
local Enum={PartType={Ball=1}}
local art=(function()
"""
record="""
end)()
local fx={n=0, peak=0, emitted=0, x=0}
function fx:draw(cf,x,y,z,color,shape,opacity)
    assert(cf==cf and x>0 and y>0 and z>0 and #color==6)
    self.n+=1
    self.emitted+=1
    self.x+=cf*x*y*z
end
local photos={}
"""
test=test.replace('    local key=""','    local signature=""\n    local key=""')
test=test.replace('        total+=1','''        for _,u in ipairs({.21,.56,.85}) do
            fx.n,fx.x=0,0
            art.draw(fx,1,p,u,1,false)
            assert(fx.n>0)
            signature..=string.format("%.6f,",fx.x)
            art.fracture(fx,1,p,u,1)
            fx.peak=math.max(fx.peak,fx.n)
        end
        total+=1''')
test=test.replace('    ids[key]=true','    assert(not photos[signature],line.text)\n    photos[signature]=true\n    ids[key]=true')
with NamedTemporaryFile(mode="w",encoding="utf-8",dir=base/"tests",suffix=".luau",delete=False) as f:
    f.write(prefix+engine+record+test+'\nprint("Draw calls",fx.emitted,"peak including fracture",fx.peak)\n')
try:
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',f.name],check=True)
finally:
    Path(f.name).unlink()
