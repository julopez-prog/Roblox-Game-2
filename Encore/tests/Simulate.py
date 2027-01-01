"""Run the actual StageManager source on the Luau CLI with mock Roblox services."""
from pathlib import Path
from tempfile import NamedTemporaryFile
import sys, subprocess

root = Path(__file__).resolve().parent
module = (root.parent / "src/server/StageManager.luau").read_text(encoding="utf-8")
setup = r"""
local function signal()
    return {Connect=function(self,f) self.callback=f end}
end
local Players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local Run={Heartbeat=signal()}
local game={GameId=0,ReplicatedStorage={BarBreak={ShotList="../src/shared/ShotList",Delivery="../src/shared/Delivery",Season="../src/shared/Season",Rules="../src/shared/Rules",Topics="../src/shared/Topics",Timeline="../src/shared/Timeline"}}}
function game:GetService(k) return ({Players=Players,RunService=Run})[k] end
local script={Parent={Director="stub",Culture="../src/server/Culture",Career="../src/server/Career",TopicRoastGenerator="../src/server/TopicRoastGenerator",AIJudgeService="../src/server/AIJudgeService"}}
local now=100
local workspace={GetServerTimeNow=function() return now end}
local Enum={PlayerPresence={Connected=true}}
local task={spawn=function(f) f() end}
local Vector3={}
local CFrame={new=function(v) return v end}
local mt={}
function Vector3.new(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
function mt.__add(a,b) return Vector3.new(a.x+b.x,a.y+b.y,a.z+b.z) end
function mt.__sub(a,b) return {Magnitude=math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2)} end
Vector3.zero=Vector3.new(0,0,0)
local function player(n)
    local root=setmetatable({},{
        __newindex=function(t,k,v) if k=="CFrame" then rawset(t,"Position",v) else rawset(t,k,v) end end})
    local p={Parent=true,Name="Tester"..n,DisplayName="Tester"..n,UserId=n,Presence=true,CharacterRemoving=signal(),
        Character={FindFirstChild=function() return root end}}
    Players[n]=p
    return p
end
function Players:GetPlayerByUserId(id) return self[id] end
local careerSource=(function()
""" + (root.parent / "src/server/Career.luau").read_text() + r"""
end)()
local oldRequire=require
local function require(k) if k=="stub" then return {} end if k==script.Parent.Career then return careerSource end return oldRequire(k) end
local Manager=(function()
"""
test = r"""
end)()
local R=require("../src/shared/Rules")
R.useAI=false
local rem={OnServerEvent=signal()}
local profiles={}
local reaction,replyCount,boos=0,0,0
local states,choices,counts,last,seenAt,owners={},{},{},{},{},{}
function rem:FireAllClients(_,rows) last=rows end
function rem:FireClient(p,event,d)
    if event=="Profile" then profiles[p]=d
    elseif event=="Wack" then reaction+=1
    elseif event=="State" then
        states[p]=d
        if d.phase=="Vote" then seenAt[p]=now end
        if d.phase=="Result" and p==owners[1] then
            assert(math.abs(now-seenAt[p]-15)<.11)
        end
    elseif event=="Reaction" then
        assert(d.index>=1 and d.index<=6)
        if p==owners[states[p].i] then
            replyCount+=1
            if d.index==6 then
                assert(p==owners[1] and states[p].turn==1)
                boos+=1
            end
        end
    elseif event=="Bar" then
        local s=states[p]
        assert(d.side==(if s.turn%2==1 then s.first else 3-s.first))
        assert(d.direction and #d.direction.beats==#d.spec.beats and d.direction.mood)
        for _,b in ipairs(d.direction.beats) do assert(b.energy>0 and b.move>=1 and b.move<=6) end
        counts[p]=(counts[p] or 0)+1
    elseif event=="Choices" then choices[p]=d
    elseif event=="Exit" then states[p]=nil end
end
Manager.start(rem)
local send=rem.OnServerEvent.callback
local function advance()
    now+=.05
    Run.Heartbeat.callback(.05)
end
local function join(p,i,mode)
    send(p,"Join",i,{mode=mode,kind=1,style=1,entry=1,level=3,city=1,crew=1})
end
local rival=player(20)
for i=1,4 do
    owners[i]=player(i)
    join(owners[i],i,if i==1 then "duel" else "bot")
end
assert(last[1].phase=="Queue")
join(rival,1,"duel")
for i=1,4 do assert(last[i].phase=="Walkout") end
join(rival,2,"watch")
assert(states[rival].i==1)
local denied=player(21)
join(denied,4,"watch")
assert(not states[denied])
local watchers={}
for i,v in ipairs(R.venues) do
    watchers[i]={}
    for k=1,v.cap+1 do
        local p=player(i*100+k)
        if i==4 then send(owners[4],"Invite",p.UserId) end
        join(p,i,"watch")
        if k<=v.cap then assert(states[p].side==0) table.insert(watchers[i],p)
        else assert(not states[p]) end
    end
    assert(last[i].count==v.cap)
end
-- Return 3 stages to empty audiences. Keep one long-term spectator on stage 1.
for i,list in ipairs(watchers) do
    for j,p in ipairs(list) do if i~=1 or j~=1 then send(p,"Leave") end end
end
local listener=player(78)
local hearing
local prev=rem.FireClient
function rem:FireClient(p,event,d)
    if p==listener then
        if event=="NearState" then hearing=d.i elseif event=="NearExit" then hearing=nil end
    end
    prev(self,p,event,d)
end
local function visit(i)
    local v=R.venues[i]
    listener.Character:FindFirstChild().CFrame=Vector3.new(v.x,4,v.z)
    for _=1,6 do advance() end
end
send(listener,"Roam",true)
visit(1) assert(hearing==1)
visit(4) assert(not hearing)
visit(2) assert(hearing==2)
send(listener,"Roam",false)
assert(not hearing)
local spectator=watchers[1][1]
local late=player(900)
local voted,reacted=false,false
local results={}
local lastDrops={}
for _=1,4500 do
    advance()
    if not reacted and states[spectator].phase=="Drop" and now-states[spectator].started>=1.3 then
        send(spectator,"Wack")
        send(spectator,"Cheer")
        send(spectator,"Wack")
        reacted=true
    end
    for _,p in ipairs({owners[1],rival,owners[2],owners[3],owners[4]}) do
        local s=states[p]
        if not s then continue end
        if s.phase=="Drop" then lastDrops[s.i]=s.deadline end
        if s.phase=="Pick" and s.active==s.side and now-s.started>.6 then
            if s.i==1 and s.turn==12 and not states[late] then join(late,1,"watch") end
            send(p,"Topic",2,1)
            assert(#choices[p]==5 and choices[p][5].weekly)
            local line=choices[p][5]
            send(p,"Fire",1,"forged text")
            assert(states[p].phase=="Pick")
            send(p,"Fire",5,line.text)
            assert(states[p].phase=="Drop")
        elseif s.phase=="Vote" and not voted then
            assert(states[spectator].eligible and not states[late].eligible)
            send(spectator,"Vote",1)
            send(spectator,"Vote",2)
            send(late,"Vote",2)
            send(owners[1],"Vote",2)
            voted=true
        elseif s.phase=="Result" and not results[s.i] then
            results[s.i]=s.result
            if s.i~=1 then assert(now-lastDrops[s.i]<1.5 and s.result.judge) end
        end
    end
    if results[1] and results[2] and results[3] and results[4] then break end
end
assert(replyCount==48 and boos==1,"only one bar had a majority Wack vote")
assert(voted and results[1].votes[1]==1 and results[1].votes[2]==0 and results[1].winner==1)
for i=1,4 do assert(results[i] and counts[owners[i]]==12) end
assert(counts[rival]==12 and counts[spectator]==12 and counts[late]==1)
assert(reacted and reaction==3 and profiles[spectator].cheers==0 and profiles[spectator].votes==1)
assert(profiles[owners[1]].xp==65 and profiles[owners[1]].lines==6)
send(owners[1],"Rematch")
assert(states[rival].phase=="Result")
send(rival,"Rematch")
assert(states[rival].phase=="Walkout" and not states[rival].result and states[rival].turn==0 and profiles[rival].rematches==1)
send(owners[1],"Leave")
send(owners[1],"Equip",6)
assert(profiles[owners[1]].look==1)
send(owners[1],"Equip",2)
assert(profiles[owners[1]].look==2)
local season=require("../src/shared/Season")
local record=season.new()
local nextRecord=season.new()
nextRecord.xp=15
local db=season.new()
db.xp=25
assert(careerSource.merge(db,record,nextRecord).xp==40)
assert(season.current(0)[1]~=season.current(604800)[1])
local visitor=player(89)
send(visitor,"Roam",true)
local v=R.venues[1]
visitor.Character:FindFirstChild().CFrame=Vector3.new(v.x,4,v.z+25)
for _=1,5 do advance() end
assert(last[1].phase=="Open")
join(visitor,1,"duel")
assert(last[1].phase=="Queue")
print("PASS 48 replies across four matches and exactly one majority Wack boo")
print("PASS public previews, dojo exclusion and exhibition preemption")
print("PASS XP, weekly rotation, mic locks, consent, reactions, store merge")
print("PASS four concurrent stages, caps 24/30/60/4, private dojo, twelve turns per venue, ballot and judge timing, invalid and duplicate submissions")
"""
with NamedTemporaryFile(mode="w", dir=root, suffix=".luau", encoding="utf-8", delete=False) as f:
    f.write(setup + module + "\n" + test)
try:
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else "luau", f.name],check=True)
finally:
    Path(f.name).unlink()
