-- Studio only. In a fresh solo Play session, run in the SERVER Command Bar at the stage picker.
-- This presentation test sends the same envelopes as StageManager without awarding results.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local players=game.Players:GetPlayers()
assert(#players==1,"Use a fresh solo Play session")
local p=players[1]
local root=p.Character.HumanoidRootPart
local initial=root.CFrame
assert(not root.Anchored and root.Position.Magnitude<30,"Run from the hub")
local shared=game.ReplicatedStorage.BarBreak
local wire=shared.Battle
local T=require(shared.Timeline)
local R=require(shared.Rules)
local G=require(game.ServerScriptService.BarBreak.TopicRoastGenerator)
local start=workspace:GetServerTimeNow()
local fighters={{name="Tempo",style=1,record="2 - 1",entry=1,crew="A",city="West Pier"},
    {name="Static",style=2,record="1 - 2",entry=4,crew="B",city="Metro Bay"}}
local sequence={{1,3,3},{5,1,8},{4,1,1},{6,2,7},{2,1,3},{3,1,6}}
root.Anchored=true
root.CFrame=R.frame(3,4)*CFrame.new(0,0,25)
local function run()
    local previous
    for n,row in ipairs(sequence) do
        local line=G.options(row[1],row[2],row[3],"T")[1]
        local side=n%2==1 and 1 or 2
        local spec=T.compile(line.text,line.tier,R.types[line.kind][4],"preview-"..n,side,3-side,previous)
        previous=spec.beats[1].vfxPresets[1]
        local t=workspace:GetServerTimeNow()
        local duration=R.lead+spec.durationMs/1000+.35
        wire:FireClient(p,"State",{phase="Drop",i=3,turn=n,active=side,side=1,started=t,deadline=t+duration,
            tempo=start,first=1,fighters=fighters})
        wire:FireClient(p,"Bar",{spec=spec,at=t+R.lead,side=side,block=false})
        task.wait(duration)
    end
end
local ok,err=pcall(run)
root.CFrame=initial
root.Anchored=false
wire:FireClient(p,"Exit",{})
assert(ok,err)
print("BARBREAK: six presentations completed")
