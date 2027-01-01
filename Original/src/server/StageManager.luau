local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local shared=game.ReplicatedStorage.BarBreak
local R=require(shared.Rules)
local Topics=require(shared.Topics)
local T=require(shared.Timeline)
local G=require(script.Parent.TopicRoastGenerator)
local Judge=require(script.Parent.AIJudgeService)
local M={}
local stages,member,records,rate={},{},{},{}
local wire
local function now() return workspace:GetServerTimeNow() end
local function idx(x,n) return typeof(x)=="number" and x>=1 and x<=n and x%1==0 end
local function count(set)
    local n=0
    for _ in pairs(set) do n+=1 end
    return n
end
local function root(p)
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
local function dist(p,s)
    local r=root(p)
    return r and (r.Position-s.center).Magnitude or math.huge
end
local function send(p,event,data)
    if p and p.Parent then wire:FireClient(p,event,data) end
end
local function cast(s,event,data)
    for p in pairs(s.clients) do send(p,event,data) end
end
local function board()
    local list={}
    for i,s in ipairs(stages) do
        list[i]={phase=s.phase,count=count(s.watch),host=s.f[1] and s.f[1].name or ""}
    end
    wire:FireAllClients("Board",list)
end
local function move(p,pos,lock)
    local r=root(p)
    if r then
        r.Anchored=lock
        r.AssemblyLinearVelocity=Vector3.zero
        r.CFrame=CFrame.new(pos)
    end
end
local function detach(p,back)
    local s=member[p]
    if not s then return end
    s.watch[p]=nil
    s.clients[p]=nil
    member[p]=nil
    if back then move(p,Vector3.new(0,5,0),false) end
    send(p,"Exit",{})
end
local function reset(s)
    for p in pairs(s.clients) do detach(p,true) end
    table.clear(s)
    local i=table.find(stages,s)
    local v=R.venues[i]
    s.i=i
    s.center=Vector3.new(v.x,4,v.z)
    s.f,s.clients,s.watch,s.seen,s.invited={},{},{},{},{}
    s.phase="Open"
    s.turn=0
    s.deadline=0
    s.active=0
    s.ballots={}
    board()
end
local function update(s,p)
    local f={}
    for k,a in ipairs(s.f) do
        f[k]={name=a.name,entry=a.entry,city=a.city,crew=a.crew,record=a.record,style=a.style}
    end
    local packet={i=s.i,phase=s.phase,turn=s.turn,active=s.active,first=s.first,deadline=s.deadline,
        started=s.started,side=s.clients[p],fighters=f,eligible=s.ballots[p]==true,voted=s.voted and s.voted[p],
        result=s.result,tempo=s.tempo,level=s.level}
    send(p,"State",packet)
end
local function phase(s,name,duration)
    s.phase=name
    s.started=now()
    s.deadline=s.started+duration
    for p in pairs(s.clients) do update(s,p) end
    board()
end
local function finish(s)
    local a,b=Judge.result(s.f[1].history),Judge.result(s.f[2].history)
    local winner=Judge.winner(a,b,s.votes)
    s.result={winner=winner,scores={a,b},votes=s.votes,judge=s.votes[1]==s.votes[2]}
    for i,f in ipairs(s.f) do
        if f.p and winner~=0 then
            local rec=records[f.p]
            local k=winner==i and 1 or 2
            rec[k]+=1
        end
    end
    phase(s,"Result",9)
end
local function start(s)
    s.first=math.random(1,2)
    s.matchStart=now()
    s.tempo=s.matchStart+5.4
    s.votes={0,0}
    s.voted={}
    phase(s,"Walkout",3.6)
end
local function fighter(p,data)
    records[p]=records[p] or {0,0}
    local rec=records[p]
    return {p=p,name=p.DisplayName,style=data.style,kind=data.kind,entry=data.entry,
        city=R.cities[data.city],crew=R.crews[data.crew],record=rec[1].." - "..rec[2],history={}}
end
local function join(p,i,data)
    if member[p] or not idx(i,4) or typeof(data)~="table" then return end
    local s=stages[i]
    if data.mode=="watch" then
        if s.phase=="Open" or s.phase=="Queue" or s.phase=="Result" or s.phase=="Vote" or count(s.watch)>=R.venues[i].cap
            or (i==4 and not s.invited[p]) then return send(p,"Notice","This show is full, private or over.") end
        member[p],s.clients[p],s.watch[p]=s,0,true
        local n=count(s.watch)-1
        move(p,s.center+Vector3.new(n%10*4-18,1,21+math.floor(n/10)*3),false)
        update(s,p)
        if s.phase=="Drop" then send(p,"Bar",s.drop) end
        board()
        return
    end
    if not idx(data.kind,8) or not idx(data.style,7) or not idx(data.entry,12) or not idx(data.level,5)
        or not idx(data.city,#R.cities) or not idx(data.crew,#R.crews) then return end
    local bot=data.mode=="bot"
    if (not bot and (i==4 or data.mode~="duel")) or (s.phase~="Open" and (bot or s.phase~="Queue")) then
        return send(p,"Notice","Stage busy. Try watching or pick another venue.")
    end
    local side=#s.f+1
    s.f[side]=fighter(p,data)
    member[p],s.clients[p]=s,side
    move(p,s.center+Vector3.new(side==1 and -5 or 5,0,27),true)
    if bot then
        s.level=if i==4 then 3 else data.level
        s.f[2]={name="MC Circuit",style=7,kind=7,entry=math.random(12),city="Server City",crew="Bot League",record="CPU",history={}}
    end
    if #s.f==2 then start(s) else phase(s,"Queue",90) end
end
local function lastTopic(s)
    return s.last and Topics[s.last.topic][s.last.sub+2]
end
local function options(s,i,j)
    local rival=s.f[3-s.active]
    local initial=rival.p and rival.p.Name:sub(1,1) or "C"
    return G.options(i,j,s.f[s.active].kind,initial,lastTopic(s))
end
local function drop(s,line,time)
    local side=s.active
    local a,b=s.f[side],s.f[3-side]
    local kind=R.types[line.kind][4]
    local spec=T.compile(line.text,line.tier,kind,tostring(s.matchStart).."-"..s.turn,side,3-side,s.lastVisual)
    s.lastVisual=spec.beats[1].vfxPresets[1]
    s.last=line
    local beat=60/R.bpm
    local offset=(time-s.tempo+beat/2)%beat-beat/2
    s.pending={line=line,offset=offset,cheers={},audience=table.clone(s.watch)}
    s.drop={spec=spec,at=now()+R.lead,side=side,block=s.focus>=3,froze=line.timeout,ai=line.ai}
    phase(s,"Drop",R.lead+spec.durationMs/1000+.35)
    cast(s,"Bar",s.drop)
end
local function nextTurn(s)
    s.turn+=1
    s.active=if s.turn%2==1 then s.first else 3-s.first
    s.focus,s.moves,s.options,s.requests=0,{},nil,0
    local human=s.f[s.active].p
    phase(s,"Pick",if human then R.pickTime else 4.6-.42*s.level)
end
local function auto(s)
    local human=s.f[s.active].p
    local level=if human then 1 else s.level
    local i=if s.last and math.random(5)<level then 6 else G.weighted(math.random(100))
    local j=math.random(#Topics[i]-2)
    if not human then s.f[s.active].kind=({4,1,3,7,8})[level] end
    local choices=options(s,i,j)
    table.sort(choices,function(a,b) return a.tier<b.tier end)
    local line=choices[math.clamp(level,1,4)]
    line.timeout=human~=nil
    local t=now()
    if not human and math.random(5)<=level then t=s.tempo+math.round((t-s.tempo)*R.bpm/60)*60/R.bpm end
    drop(s,line,t)
end
local function settle(s)
    local a,b=s.f[s.active],s.f[3-s.active]
    local h=s.pending
    local row=Judge.score(h.line,a.history,b.history[#b.history],h.offset,count(h.cheers),count(h.audience),s.drop.spec)
    table.insert(a.history,row)
    if s.i==4 and a.p then s.level=math.clamp(s.level+(row.points>=105 and 1 or -1),1,5) end
    if s.turn<6 then return nextTurn(s) end
    for p in pairs(s.watch) do
        if dist(p,s)<=R.venues[s.i].radius and R.eligible(s.seen[p] or 0,now()-s.matchStart) then s.ballots[p]=true end
    end
    if next(s.ballots) then phase(s,"Vote",15) else finish(s) end
end
local function leave(p,back)
    local s=member[p]
    if not s then return end
    if s.watch[p] then detach(p,back) board() return end
    if s.phase=="Result" then detach(p,back) return end
    cast(s,"Notice","Battler left. Stage reset.")
    reset(s)
end
local function command(p,cmd,x,y)
    if p.Presence~=Enum.PlayerPresence.Connected then return end
    local t=now()
    local r=rate[p]
    if not r or t-r.start>1 then r={start=t,n=0} rate[p]=r end
    r.n+=1
    if r.n>14 then return end
    if cmd=="Board" then board() return end
    if cmd=="Join" and root(p) then join(p,x,y) return end
    local s=member[p]
    if not s then return end
    local side=s.clients[p]
    if cmd=="Leave" then leave(p,true) return end
    if cmd=="Invite" and side==1 and s.i==4 and typeof(x)=="number" and x%1==0 and math.abs(x)<1e14 then
        local guest=Players:GetPlayerByUserId(x)
        if guest and not member[guest] and not s.invited[guest] then
            s.invited[guest]=true
            send(guest,"Invite",p.DisplayName)
        end
        return
    end
    if dist(p,s)>R.venues[s.i].hard or t>=s.deadline then return end
    if s.phase=="Vote" and cmd=="Vote" and idx(x,2) and s.ballots[p] and not s.voted[p] then
        s.voted[p]=true
        s.votes[x]+=1
        update(s,p)
    elseif s.phase=="Pick" and side==s.active then
        if cmd=="Topic" and idx(x,6) and idx(y,#Topics[x]-2) and s.requests<24 then
            s.requests+=1
            local list=options(s,x,y)
            s.options=list
            send(p,"Choices",list)
            if s.requests<=2 and R.useAI then
                local kind=s.f[side].kind
                local prior=lastTopic(s)
                task.spawn(function()
                    local ok,extra=pcall(G.compose,x,y,kind,prior)
                    if ok and extra and s.phase=="Pick" and s.options==list then
                        table.insert(list,extra)
                        send(p,"Choices",list)
                    end
                end)
            end
        elseif cmd=="Fire" and s.options and idx(x,#s.options) and s.options[x].text==y then
            drop(s,s.options[x],t)
        end
    elseif cmd=="Move" and s.phase=="Pick" and side>0 and side~=s.active and idx(x,3) then
        if t-(s.moves[p] or 0)<.35 then return end
        s.moves[p]=t
        if x==3 then s.focus=math.min(3,s.focus+1) end
        cast(s,"Move",{side=side,id=x,focus=s.focus})
    elseif cmd=="Cheer" and s.phase=="Drop" and s.pending.audience[p] and not s.pending.cheers[p]
        and t>=s.drop.at and t<=s.drop.at+1.5 and dist(p,s)<=R.venues[s.i].radius then
        s.pending.cheers[p]=true
        cast(s,"Cheer",count(s.pending.cheers))
    end
end
local function step(s,t,dt)
    if s.phase=="Open" then return end
    for p in pairs(s.watch) do
        if dist(p,s)>R.venues[s.i].hard then detach(p,false) board()
        elseif s.matchStart and dist(p,s)<=R.venues[s.i].radius then s.seen[p]=(s.seen[p] or 0)+dt end
    end
    if t<s.deadline then return end
    if s.phase=="Walkout" then phase(s,"Coin",1.8)
    elseif s.phase=="Coin" then nextTurn(s)
    elseif s.phase=="Pick" then auto(s)
    elseif s.phase=="Drop" then settle(s)
    elseif s.phase=="Vote" then finish(s)
    else reset(s) end
end
function M.start(remote)
    wire=remote
    for i,v in ipairs(R.venues) do
        stages[i]={i=i,phase="Open",watch={},f={},clients={}}
    end
    for _,s in ipairs(stages) do reset(s) end
    local function bind(p)
        p.CharacterRemoving:Connect(function() leave(p,false) end)
    end
    Players.PlayerAdded:Connect(bind)
    for _,p in ipairs(Players:GetPlayers()) do bind(p) end
    Players.PlayerRemoving:Connect(function(p)
        leave(p,false)
        records[p],rate[p]=nil,nil
        for _,s in ipairs(stages) do s.invited[p],s.seen[p],s.ballots[p]=nil,nil,nil end
    end)
    wire.OnServerEvent:Connect(command)
    local elapsed=0
    Run.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.05 then return end
        local t=now()
        for _,s in ipairs(stages) do step(s,t,elapsed) end
        elapsed=0
    end)
end
return M
