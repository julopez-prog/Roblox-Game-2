-- Run in the server command bar during a fresh solo Studio session.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsServer())
local players=game.Players:GetPlayers()
assert(#players==1,"Only use in a solo test")
local p=players[1]
local root=p.Character.HumanoidRootPart
assert(not root.Anchored and root.Position.Magnitude<30)
local saved=root.CFrame
local shared=game.ReplicatedStorage.BarBreak
local r=shared.Battle
local R=require(shared.Rules)
local T=require(shared.Timeline)
local S=require(shared.Season)
local function tour()
    root.Anchored=true
    local a={name="Tempo",entry=1,style=2,city="Metro Bay",crew="South",record="12 - 3",look=3}
    local b={name="Static",entry=2,style=7,city="West Pier",crew="North",record="9 - 2",look=5}
    for i=1,6 do
        local n=({1,2,3,4,1,2})[i]
        local v=R.venues[n]
        root.CFrame=R.frame(n,4)*CFrame.new(0,0,25)
        a.entry=i*2-1
        b.entry=i*2
        local function state(phase,t,side)
            local now=workspace:GetServerTimeNow()
            r:FireClient(p,"State",{phase=phase,i=n,turn=phase=="Walkout" and 0 or 1,active=1,side=side,started=now,
                deadline=now+t,tempo=now,first=1,eligible=true,fighters={a,b}})
        end
        state("Walkout",R.intro*2,1)
        task.wait(R.intro*2+.05)
        if i==1 or i==3 then
            local pick=i==1 and "Oh fudge, you dropped the punch before the judge!" or S.current()[3]
            local spec=T.compile(pick,3,"scheme","tour",1,2)
            local duration=R.lead+spec.durationMs/1000+.35
            local side=i==1 and 1 or 0
            state("Drop",duration,side)
            r:FireClient(p,"Bar",{spec=spec,at=workspace:GetServerTimeNow()+R.lead,side=1,bonus=true})
            task.wait(duration)
            if side==0 then state("Vote",3,0) task.wait(3) end
        end
        r:FireClient(p,"Exit",{})
        task.wait(.3)
    end
end
local ok,err=pcall(tour)
root.CFrame=saved
root.Anchored=false
r:FireClient(p,"Exit",{})
assert(ok,err)
print("BARBREAK tour complete, twelve walkouts and four venues")
