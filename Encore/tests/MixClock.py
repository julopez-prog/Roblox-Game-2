"""Run the actual AudioBed timing code against a deterministic playback clock.
These tests model audio position, not synthesis quality, loudness or device output.
"""
from pathlib import Path
from tempfile import NamedTemporaryFile
import subprocess

here = Path(__file__).resolve().parent
bed = (here.parent / 'src/client/AudioBed.luau').read_text('utf8')
tour = (here / 'StageTour.luau').read_text('utf8')
lines = tour[tour.index('    local lines='):tour.index('    for i=1,6 do')]
src = '''
local R=require("../src/shared/Rules")
local T=require("../src/shared/Timeline")
local D=require("../src/shared/Delivery")
local Sheet=require("../src/shared/ShotList")
local Enum={AssetFetchStatus={Success=1}}
local task={spawn=function(f) f() end,delay=function(_,f) f() end}
local now=0
local os={clock=function() return now end}
local Audio=(function()
''' + bed[bed.index('local A={}'):] + '\nend)()\n' + lines + '''
local function clip(len)
    return {TimePosition=0,TimeLength=len,IsPlaying=false,IsReady=true,Volume=0,
        LoadAsync=function() return 1 end,Play=function(s) s.IsPlaying=true end,
        Pause=function(s) s.IsPlaying=false end,Stop=function(s) s.IsPlaying=false end}
end
local count,overlaps,late,skipped,joins=0,0,0,0,0
for i,row in lines do
    local spec=T.compile(row[1],row[2],"scheme","tour-"..i,1,2)
    local plan=D.plan(spec)
    local take=assert(Sheet.get(spec,row[3]))
    local limit=spec.durationMs/1000
    -- Check the listener joining a short clip near the end of a cinematic.
    -- The old absolute-time seek could land at the clip's end and play silence.
    for _,fraction in {.6,.7,.8,.9} do
        local v=clip(limit*.65)
        local a=setmetatable({voice=v,limit=limit,fit=.95,ready=true},{__index=Audio})
        a:speak(limit*fraction)
        assert(v.IsPlaying and math.abs(v.TimePosition/v.TimeLength-fraction)<.001)
        joins+=1
    end
    for _,fps in {24,30,60} do
        for _,ratio in {.82,1,1.15,1.25,1.31} do
            for _,delay in {0,.18,.42} do
                local v=clip(limit*ratio)
                local a=setmetatable({pitch={},voices={v},token=0,hosts={},audience={},hits={},pool={},chants={}}, {__index=Audio})
                a:prepare({spec=spec,side=1,direction=plan,take=take})
                assert(a.ready)
                local start,slow,fast=nil,10,0
                local dt=1/fps
                for frame=0,math.ceil((limit+.06)*fps)-1 do
                    local t=frame*dt
                    if t>=delay and t<limit then
                        a:speak(t)
                        if v.IsPlaying and not start then start=v.TimePosition end
                        for k,b in spec.beats do
                            local u=(1000*t-b.startMs)/b.durationMs
                            if u>=0 and u<1 then a:expression(plan.beats[k],u,t/limit) end
                        end
                        slow=math.min(slow,v.PlaybackSpeed)
                        fast=math.max(fast,v.PlaybackSpeed)
                    end
                    if v.IsPlaying then
                        v.TimePosition+=v.PlaybackSpeed*math.min(dt,limit+.06-t)
                        if v.TimePosition>=v.TimeLength then v.IsPlaying=false end
                    end
                end
                assert(start and slow<fast and slow>.75 and fast<=1.55)
                count+=1
                if v.IsPlaying then overlaps+=1 end
                if v.TimePosition<v.TimeLength then late+=1 end
                if delay<=.18 and start>0 then skipped+=1 end
            end
        end
    end
end
print("Modeled lines",count,"overlaps",overlaps,"unfinished",late,"lost openings on short delays",skipped)
print("Late spectator joins",joins)
assert(count==270 and overlaps==0 and late==0 and skipped==0 and joins==24)
-- Exercise simultaneous network/audio events without time-based sleeps.
for _,mode in {"immediate","tail","stalled","cancel","boo"} do
    now=0
    local v,shout=clip(1),clip(1)
    local k=mode=="boo" and 6 or 1
    local room=0
    local a=setmetatable({voice=v,voices={v},token=0,hosts={},audience={},hits={},pool={},chants={shout},
        cue=function() end,roomSound=function() assert(not v.IsPlaying) room+=1 return true end},{__index=Audio})
    a.chants[k]=shout
    if mode~="immediate" then v:Play() end
    task.wait=function()
        assert(not shout.IsPlaying and room==0 and now<.3)
        now+=.03
        if mode=="tail" and now>=.09 then v.IsPlaying=false end
        if mode=="cancel" then a:cancel() end
    end
    a:chant(k)
    assert(not v.IsPlaying and shout.IsPlaying==(mode~="cancel"))
    assert(room==((mode=="boo" or mode=="cancel") and 0 or 1))
    if mode=="stalled" then assert(now>=.26 and now<.3) end
    if mode=="tail" then assert(now>=.09 and now<.2) end
    a:cancel(true)
    assert(shout.IsPlaying==(mode~="cancel"))
    a:cancel()
    assert(not shout.IsPlaying)
end
print("PASS instant, delayed, stalled, canceled and boo reactions")
-- A blocked line gets one unrelated clean ad-lib. Cancellation must also
-- invalidate an in-flight load, even if a later request succeeds.
for _,mode in {"blocked","offline","cancel","interrupt"} do
    local v=clip(1)
    local a=setmetatable({pitch={},voices={v},token=0,hosts={},audience={},hits={},pool={},chants={}}, {__index=Audio})
    local spec=T.compile("Lights on the stage, time to turn the page!",3,"scheme","load",1,2)
    local spoken={}
    v.LoadAsync=function(self)
        table.insert(spoken,self.Text)
        if mode=="cancel" or mode=="interrupt" and #spoken==2 then a:cancel() end
        if mode=="offline" then error("offline") end
        return #spoken==1 and 0 or 1
    end
    a:prepare({spec=spec,side=1,direction=D.plan(spec)})
    assert(#spoken==(mode=="cancel" and 1 or 2))
    if #spoken==2 then assert(spoken[2]~=spoken[1] and spoken[2]~=spec.text) end
    assert(a.ready==(mode=="blocked"))
    if a.ready then
        a:speak(0)
        assert(a.adLib and v.IsPlaying)
    else
        assert(not v.IsPlaying)
    end
end
print("PASS alternate delivery, offline failure and cancellation on either load")
'''
with NamedTemporaryFile('w', dir=here, suffix='.luau', encoding='utf-8', delete=False) as f:
    f.write(src)
try:
    subprocess.run(['luau', f.name], check=True)
finally:
    Path(f.name).unlink()
