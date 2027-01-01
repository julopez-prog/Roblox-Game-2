"""Emit a standalone, side-effect-free Studio geometry probe to stdout.
Only Luau tables and Roblox value types are used. No place, disk or service access
in the generated probe. A separate Play test is necessary for real sound and UI.
"""
from pathlib import Path
base=Path(__file__).resolve().parents[1]/"src"
def get(f):return (base/(f+".luau")).read_text("utf-8-sig")
def section(s,start,end):return s[s.index(start):s.index(end)]
def mod(name,s):return "local "+name+"=(function()\n"+s+"\nend)()\n"
x="""local function noop() end
local Instance={new=function() return {} end}
local now=0
local cam={}
local root={}
local P={Character={FindFirstChild=function() return root end}}
local workspace={CurrentCamera=cam,GetServerTimeNow=function() return now end}
"""
x+=mod('R',get('shared/Rules'))+mod('D',get('shared/Delivery'))+mod('Story',get('shared/Story'))
x+=mod('Parody',get('shared/ParodyResolver'))
x+=mod('T','local Rules=R\nlocal T={}'+get('shared/Timeline').split('local T={}',1)[1])
x+=mod('Rig',get('client/ShowRig'))+mod('E',get('client/Effects'))+mod('Art',get('client/Illustrate'))
room=get("client/Room")
x+=mod('Room',section(room,'local Room={}','local function part')+section(room,'function Room:react','function Room:remove')+'return Room')
x+=mod('Sheet',get('shared/ShotList'))
x+=mod('Film',get('client/Cinema').split('\n',1)[1].replace('local Art=require(script.Parent.Illustrate)',''))
audio=get('client/AudioBed')
x+=mod('Audio','local A={}\n'+section(audio,'local inflections=','function A:speak')+section(audio,'local function approach','function A:step')+'return A')
control=get('client/BarToVisualController')
x+=mod('B',section(control,'local V,C,A=','function B.new')+section(control,'function B:reaction','function B:move')+control[control.index('function B:deform'):])
x+="""
local attrs={}
local gui={impact=noop,overhead=noop,bubble={},words={},comic={},slate={}}
local show={SetAttribute=function(_,k,v) attrs[k]=v end}
local audio=setmetatable({step=noop,speak=noop,hit=noop,cue=noop,announce=noop,chant=noop,
 prepare=function(self,d) self.plan=d.direction self.take=d.take end,fit=1,pitch={},voice={},score={},gain=0,duck=0,songs={}}, {__index=Audio})
for _,name in R.stageMusic do
    audio.songs[name]={TimeLength=19.2,IsReady=true,Volume=0,Play=function(s) s.IsPlaying=true end,Stop=function(s) s.IsPlaying=false end}
end
local room=setmetatable({emcee=Rig.new(1,nil,3),crowd={},faces=noop,walk=noop,call={}}, {__index=Room})
for i=1,12 do room.crowd[i]={head={},hair={},body={},legs={},patch={},left={},right={},mouth={}} end
local v=setmetatable({venue=1,show=show,gui=gui,audio=audio,room=room,world={{},{},{},{}},rigs={Rig.new(1),Rig.new(2)},ink={},fx=E.new()}, {__index=B})
local frames,peak,reacts,entrances,plans,returns=0,0,0,0,0,0
local scenes=0
local maxX,maxY,minPitch,maxPitch=0,0,99,0
local function tick()
    v:step(1/60)
    frames+=1
    peak=math.max(peak,v.fx.n)
    assert(v.fx.n<200,"effect pool exhausted")
    if frames%15==0 then task.wait() end
end
for i=1,4 do
    v.venue=i
    local stage=R.venues[i]
    root.Position=Vector3.new(stage.x,4,stage.z+22)
    cam.ViewportSize=Vector2.new(1920,1080)
    v.s={phase="Walkout",tempo=0,started=0,side=1,fighters={{entry=1},{entry=2}}}
    for e=(i-1)*3+1,i*3 do
        local j=(e-1)%2+1
        v.s.fighters[j].entry=e
        for _,age in {.03,.45,1.1,1.94} do
            now=(j-1)*R.intro+age
            tick()
        end
        entrances+=1
    end
    for step=1,85 do assert(audio:musicStep(1/60,step/60,step<40,true,i,1)) end
    assert(audio.songs[R.stageMusic[i]].Volume>.99 and audio.gain>.35)
    local _,outside=R.gate(i,stage.hard)
    audio:musicStep(1/60,2,false,true,i,outside)
    assert(audio.score.Volume==0,"venue track leaked beyond "..stage.name.." boundary")
    audio:musicStep(1/60,2.02,false,true,i,1)
    assert(audio.score.Volume>0 and audio.songs[R.stageMusic[i]].IsPlaying,"failed re-entry")
    v.s.phase="Drop"
    for j=1,3 do
        local line="You watch reruns 24/7, even the remote needs a break!"
        local spec=T.compile(line,j,"punchline","tv"..i..j,1,2)
        for mode=1,3 do
            local ratio=({16/9,844/390,390/844})[mode]
            cam.ViewportSize=Vector2.new(ratio*900,900)
            v.low=mode==2
            gui.roam=mode==3 and i<4
            gui.preview=gui.roam and v.s or nil
            v.s.side=mode==1 and 1 or 0
            local side=1+(j%2)
            v:bar({at=100,spec=spec,side=side})
            local seen={}
            for k,beat in spec.beats do
                for _,f in {.015,.27,.54,.86,.985} do
                    now=100+(beat.startMs+beat.durationMs*f)/1000
                    tick()
                    assert(cam.CFrame.Y>100 and v.wasCut and v.fx.n>20,"missing lounge")
                    assert(attrs.Clause==k and attrs.BarId==spec.barId)
                    seen[k]=attrs.Scene
                    minPitch=math.min(audio.pitch.Pitch,minPitch)
                    maxPitch=math.max(audio.pitch.Pitch,maxPitch)
                    for _,rig in v.rigs do
                        for _,row in rig.parts do
                            local part=row[1]
                            assert(part.CFrame.Y>100 and part.CFrame.Y<195,"out of set")
                            if row[2]=="Head" then
                                local a=cam.CFrame:PointToObjectSpace(part.CFrame.Position)
                                local half=-a.Z*math.tan(math.rad(cam.FieldOfView)/2)
                                assert(half>0)
                                maxX=math.max(maxX,math.abs(a.X)/(half*ratio))
                                maxY=math.max(maxY,math.abs(a.Y)/half)
                            end
                        end
                    end
                end
            end
            assert(seen[2]=="clock.spin" and seen[3]=="remote.sleep")
            plans+=1
            now=100+spec.durationMs/1000+.01
            tick()
            if gui.roam then assert(cam.CameraType==Enum.CameraType.Custom)
            else assert(cam.CFrame.Y<20) end
            assert(v.fx.n==0,"uncleared props")
            returns+=1
        end
    end
    gui.roam=false gui.preview=nil
    local cases={
        {"You vanished from the lobby, the recycle bin declined, watch the front row rise!",4},
        {"That order was heavy, WcBurgir fries 24/7!",5},
        {"Your fade went missing, check the lost and found!",2},
        {"I'm the king of the board, checkmate every move.",3},
        {"Those socks smell wild, the front row cries boohoo!",3},
        {"That couch knows your name, your snacks got top billing!",5},
        {"Tokyo neon cuts the night, your live stream ducked out of sight!",5,1},
        {"Full Wi-Fi bars all around, your chat just left without a sound!",5,10000},
        {"Your cut draws a crowd, even combs laugh out loud!",3,nil,3},
        {"Your bars buffer on stage, the replay beat you here, watch the front row rise!",4,nil,2},
        {"Your sneakers smell like trouble, even the breeze went home!",3,nil,4},
        {"Your name starts with A, that stands for Autotune!",2},
        {"You called that Couch Potato, I sent it right back!",3},
    }
    for n,row in cases do
        local spec=T.compile(row[1],row[2],"scheme","case"..n,1,2)
        v.low=i==2
        v.s.side=1
        v:bar({at=120,spec=spec,side=1+n%2,culture=row[3]})
        assert(v.drop.take and attrs.GuideId==v.drop.take.code and attrs.Signature==(row[2]==5),row[1])
        if row[4] then assert(v.drop.take.mode==row[4]) end
        for k,beat in spec.beats do
            assert(v.drop.pages[k].explicit,beat.clause)
            for _,f in {.05,.34,.62,.89} do
                now=120+(beat.startMs+beat.durationMs*f)/1000
                tick()
                assert(gui.slate.Visible and gui.slate.Text~="")
                assert(v.wasCut==Film.isSet(v.drop.take))
                assert(v.fx.n>0 and attrs.Clause==k and attrs.BarId==spec.barId)
                if n==1 then assert(attrs.Scene==({"door.erase","bin.deny","crowd.rise"})[k]) end
            end
        end
        now=120+spec.durationMs/1000+.03
        tick()
        assert(v.fx.n==0 and not v.wasCut and not gui.slate.Visible)
        scenes+=1
    end
    for k=1,6 do
        v:reaction({id=v.drop.spec.barId,index=k})
        now+=.52
        tick()
        assert(room.call.Visible and #room.call.Text>2 and room.crowd[2].speaking)
        now+=1.4
        tick()
        assert(not room.call.Visible and not room.crowd[2].speaking)
        reacts+=1
    end
end
assert(maxX<.88 and maxY<.84 and maxPitch>minPitch and reacts==24 and returns==36 and scenes==52)
return string.format("frames %d plans %d camera returns %d intros %d reactions %d peak %d head offsets %.3f x %.3f pitch %.3f to %.3f", frames,plans,returns,entrances,reacts,peak,maxX,maxY,minPitch,maxPitch)
"""
assert not any(bad in x for bad in ["game.","game:","require(","GetService(","_G.","loadstring(","task.spawn","getfenv","setfenv","shared."])
print(x)
