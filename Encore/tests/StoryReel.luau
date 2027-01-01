-- Server Command Bar, single Studio player at menu. Replays the exact reported line.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local p=game.Players:GetPlayers()[1]
assert(#game.Players:GetPlayers()==1)
local r=p.Character.HumanoidRootPart
local cf=r.CFrame
assert(not r.Anchored)
local sh=game.ReplicatedStorage.BarBreak
local T,R=require(sh.Timeline),require(sh.Rules)
local G=require(game.ServerScriptService.BarBreak.TopicRoastGenerator)
local wire=sh.Battle
local f={{name="Tempo",tone=1,avatar=1,praise=4,style=4,entry=3,crew="West",city="Metro Bay",record="4 - 1"},
    {name="Static",tone=3,avatar=2,praise=3,style=1,entry=1,crew="East",city="New Heights",record="2 - 2"}}
local line=G.arrange(3,3,8,"Easy Win","213")
assert(line.text:find("vanished") and line.text:find("recycle bin"))
local function perform()
    r.Anchored=true
    r.CFrame=R.frame(1,4)*CFrame.new(0,0,25)
    local now=workspace:GetServerTimeNow()
    wire:FireClient(p,"State",{phase="Walkout",i=1,turn=0,active=0,side=1,started=now,deadline=now+2*R.intro,tempo=now,first=2,fighters=f,row={}})
    task.wait(2*R.intro)
    now=workspace:GetServerTimeNow()
    local spec=T.compile(line.text,4,"haymaker","recycle",2,1)
    local delay=R.lead+spec.durationMs/1000
    wire:FireClient(p,"State",{phase="Drop",i=1,turn=9,active=2,side=1,started=now,deadline=now+delay+1.86,tempo=now,first=2,fighters=f,row={}})
    wire:FireClient(p,"Bar",{ai=true,spec=spec,at=now+R.lead,side=2})
    task.wait(R.lead+1.54)
    wire:FireClient(p,"WarmChant",2)
    task.wait(delay-R.lead-1.54+.06)
    wire:FireClient(p,"Reaction",{id="recycle",index=2})
    task.wait(1.8)
end
local ok,err=pcall(perform)
r.Anchored=false r.CFrame=cf
wire:FireClient(p,"Exit",{})
assert(ok,err)
print("Encore regression completed")
