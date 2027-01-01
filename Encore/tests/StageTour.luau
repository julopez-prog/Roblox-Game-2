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
local function tour()
    root.Anchored=true
    local a={name="Tempo",entry=1,style=2,city="Metro Bay",crew="South",record="12 - 3",look=3}
    local b={name="Static",entry=2,style=7,city="West Pier",crew="North",record="9 - 2",look=5}
    local lines={
        {"You watch reruns 24/7, even the remote needs a break!",1},
        {"Your bars buffer on stage, the replay beat you here, watch the front row rise!",4},
        {"Your cut draws a crowd, even combs laugh out loud!",3},
        {"Your sneakers smell like trouble, even the breeze went home!",3},
        {"That couch knows your name, your snacks got top billing!",5},
        {"Tokyo neon cuts the night, your live stream ducked out of sight!",5,1},
    }
    for i=1,6 do
        local n=({1,2,3,4,1,2})[i]
        root.CFrame=R.frame(n,4)*CFrame.new(0,0,25)
        a.entry=i*2-1
        b.entry=i*2
        a.tone,b.tone=i%4+1,(i+1)%4+1
        a.praise,b.praise=i%4+1,4
        local spitter=i%2+1
        local function state(phase,t,side)
            local now=workspace:GetServerTimeNow()
            r:FireClient(p,"State",{phase=phase,i=n,turn=phase=="Walkout" and 0 or 1,active=spitter,side=side,started=now,
                deadline=now+t,tempo=now,first=1,eligible=true,fighters={a,b}})
        end
        state("Walkout",R.intro*2,1)
        task.wait(R.intro*2+.05)
        local row=lines[i]
        local spec=T.compile(row[1],row[2],"scheme","tour-"..i,spitter,3-spitter)
        local duration=R.lead+spec.durationMs/1000+1.86
        local side=i==3 and 0 or 1
        state("Drop",duration,side)
        r:FireClient(p,"Bar",{spec=spec,at=workspace:GetServerTimeNow()+R.lead,side=spitter,bonus=true,culture=row[3]})
        task.wait(R.lead+1.51)
        r:FireClient(p,"WarmChant",i)
        task.wait(spec.durationMs/1000+.06-1.51)
        r:FireClient(p,"Reaction",{id=spec.barId,index=i})
        task.wait(1.8)
        if side==0 then state("Vote",3,0) task.wait(3) end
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
