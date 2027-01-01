local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local shared=game.ReplicatedStorage.BarBreak
local R=require(shared.Rules)
local Topics=require(shared.Topics)
local T=require(shared.Timeline)
local G=require(script.Parent.TopicRoastGenerator)
local Judge=require(script.Parent.AIJudgeService)
local S=require(shared.Season)
local C=require(script.Parent.Career)
local D=require(shared.Delivery)
local Sheet=require(shared.ShotList)
local Culture=require(script.Parent.Culture)
local Director=require(script.Parent.Director)
local nearby,roaming={},{}
local groups={"a travel guide","a history lesson","a zoo tour","a shopping list","a highlight reel"}
local M={}
local stages,member,rate={},{},{}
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
    if event=="Bar" or event=="WarmChant" or event=="Reaction" or event=="Direction" or event=="Move" then
        for p,v in pairs(nearby) do if v==s then send(p,"Near"..event,data) end end
    end
end
local function board(player)
    local list={}
    for i,s in ipairs(stages) do
        list[i]={phase=s.demo and "Open" or s.phase,count=count(s.watch),host=not s.demo and s.f[1] and s.f[1].name or ""}
    end
    if player then send(player,"Board",list) else wire:FireAllClients("Board",list) end
end
local function move(p,pos,lock)
    local r=root(p)
    if r then
        r.Anchored=lock
        r.AssemblyLinearVelocity=Vector3.zero
        r.CFrame=CFrame.new(pos)
    end
end
local rowChanged
local function detach(p,back)
    local s=member[p]
    if not s then return end
    local viewer=s.watch[p]
    s.watch[p]=nil
    s.clients[p]=nil
    member[p]=nil
    if viewer and not s.clearing then rowChanged(s) end
    if back then move(p,Vector3.new(0,5,15),false) end
    send(p,"Exit",{})
end
local function unlisten(p)
    if nearby[p] then nearby[p]=nil send(p,"NearExit",{}) end
end
local function reset(s)
    s.clearing=true
    for p,v in pairs(nearby) do if v==s then unlisten(p) end end
    for p in pairs(s.clients) do detach(p,true) end
    table.clear(s)
    local i=table.find(stages,s)
    local v=R.venues[i]
    s.i=i
    s.center=Vector3.new(v.x,4,v.z)
    s.f,s.clients,s.watch,s.seen,s.invited={},{},{},{},{}
    s.phase="Open"
    if workspace.BarbreakHub then
        local stage=workspace.BarbreakHub["S"..s.i]
        for _,key in ipairs({"BlueScore","RedScore"}) do stage[key].SurfaceGui.Title.Text="OPEN" end
    end
    s.turn=0
    s.deadline=0
    s.active=0
    s.ballots={}
    board()
end
local function frontRow(s)
    local ids={}
    for viewer in pairs(s.watch) do table.insert(ids,viewer.UserId) end
    table.sort(ids)
    return ids
end
rowChanged=function(s)
    local ids=frontRow(s)
    for viewer in pairs(s.clients) do send(viewer,"FrontRow",ids) end
    for viewer,v in pairs(nearby) do if v==s then send(viewer,"FrontRow",ids) end end
end
local function update(s,p)
    local f={}
    for k,a in ipairs(s.f) do
        f[k]={avatar=a.avatar or k,tone=a.tone or 1,praise=a.praise or 4,name=a.name,entry=a.entry,city=a.city,crew=a.crew,record=a.record,style=a.style,look=a.look}
    end
    local packet={row=frontRow(s),demo=s.demo,i=s.i,phase=s.phase,turn=s.turn,active=s.active,first=s.first,deadline=s.deadline,
        started=s.started,side=s.clients[p],fighters=f,eligible=s.ballots[p]==true,voted=s.voted and s.voted[p],
        result=s.result,tempo=s.tempo,level=s.level,quick=s.quick}
    if nearby[p]==s then
        packet.side=0
        send(p,"NearState",packet)
    else send(p,"State",packet) end
end
local function phase(s,name,duration)
    s.phase=name
    if workspace.BarbreakHub then
        local stage=workspace.BarbreakHub["S"..s.i]
        for j,key in ipairs({"BlueScore","RedScore"}) do
            local title=stage[key].SurfaceGui.Title
            local f=s.f[j]
            title.TextWrapped=true
            title.Text=if not f then "OPEN" elseif s.result then f.name.."\n"..s.result.scores[j].total.." / 100"
                else f.name.."\n"..(s.turn==0 and f.record or "R"..math.ceil(s.turn/2).." / "..R.rounds)
        end
    end
    s.started=now()
    s.deadline=s.started+duration
    for p in pairs(s.clients) do update(s,p) end
    for p,v in pairs(nearby) do if v==s then update(s,p) end end
    board()
end
local function finish(s)
    local a,b=Judge.result(s.f[1].history),Judge.result(s.f[2].history)
    local winner=Judge.winner(a,b,s.votes)
    s.result={winner=winner,scores={a,b},votes=s.votes,judge=s.votes[1]==s.votes[2]}
    for i,f in ipairs(s.f) do
        if f.p and member[f.p]==s then
            local q=C.get(f.p)
            q.matches+=1
            local earned=0
            for _,row in ipairs(f.history) do
                if not row.timeout then earned+=1 end
            end
            if winner~=0 then
                if winner==i then q.wins+=1 else q.losses+=1 end
            end
            if earned>0 then q.xp+=15+(winner==i and 10 or 0) end
            C.metric(f.p,"Verdict")
            send(f.p,"Profile",q)
        end
    end
    for p in pairs(s.watch) do C.metric(p,"StayedForVerdict") end
    s.again={}
    phase(s,"Result",12)
end
local function start(s)
    s.result,s.last,s.lastVisual,s.drop,s.pending=nil,nil,nil,nil,nil
    s.seen,s.ballots,s.turn,s.active={},{},0,0
    s.delivery=nil
    s.lastReply=nil
    for i,f in ipairs(s.f) do
        f.history={}
        f.delivery=nil
        if f.p then
            local q=C.get(f.p)
            f.record=q.wins.." - "..q.losses
            f.look=q.look
            C.metric(f.p,"MatchStart")
        end
    end
    s.first=s.quick and 1 or math.random(1,2)
    s.matchStart=now()
    s.tempo=s.matchStart+R.intro*2+1.8
    s.votes={0,0}
    s.voted={}
    phase(s,"Walkout",R.intro*2)
end
local function fighter(p,data)
    local rec=C.get(p)
    return {p=p,name=p.DisplayName,tone=idx(data.tone,4) and data.tone or 1,
        praise=idx(data.praise,4) and data.praise or 4,avatar=idx(data.avatar,2) and data.avatar or 1,style=data.style,kind=data.kind,entry=data.entry,
        city=R.cities[data.city],crew=R.crews[data.crew],look=rec.look,record=rec.wins.." - "..rec.losses,history={}}
end
local function point(s,x,y,z)
    local yaw=R.venues[s.i].yaw
    return s.center+Vector3.new(x*math.cos(yaw)+z*math.sin(yaw),y,z*math.cos(yaw)-x*math.sin(yaw))
end
local function join(p,i,data)
    if member[p] or not idx(i,4) or typeof(data)~="table" then return end
    local s=stages[i]
    if data.mode=="watch" then
        if s.demo then return send(p,"Notice","This is an exhibition. Pick a stage to play.") end
        if s.phase=="Open" or s.phase=="Queue" or s.phase=="Result" or s.phase=="Vote" or count(s.watch)>=R.venues[i].cap
            or (i==4 and not s.invited[p]) then return send(p,"Notice","This show is full, private or over.") end
        unlisten(p) roaming[p]=nil
        member[p],s.clients[p],s.watch[p]=s,0,true
        C.metric(p,"WatchStart")
        local n=count(s.watch)-1
        move(p,point(s,n%10*4-18,1,19+math.floor(n/10)*3),false)
        update(s,p)
        rowChanged(s)
        if s.phase=="Drop" then send(p,"Bar",s.drop) end
        board()
        return
    end
    if not idx(data.kind,8) or not idx(data.style,7) or not idx(data.entry,12) or not idx(data.level,5)
        or not idx(data.city,#R.cities) or not idx(data.crew,#R.crews) then return end
    local bot=data.mode=="bot"
    if s.demo and (bot or data.mode=="duel") then reset(s) end
    if (not bot and (i==4 or data.mode~="duel")) or (s.phase~="Open" and (bot or s.phase~="Queue")) then
        return send(p,"Notice","Stage busy. Try watching or pick another venue.")
    end
    unlisten(p) roaming[p]=nil
    local side=#s.f+1
    s.f[side]=fighter(p,data)
    if p.SetAttribute then p:SetAttribute("EncoreLook",s.f[side].avatar) end
    member[p],s.clients[p]=s,side
    move(p,point(s,side==1 and -5 or 5,0,-19),true)
    if bot then
        s.quick=data.quick==true
        if s.quick then C.metric(p,"QuickStart") end
        s.level=if i==4 then 3 else data.level
        s.f[2]={avatar=3-s.f[1].avatar,tone=3,praise=3,name="MC Circuit",style=7,kind=7,entry=math.random(12),city="Server City",crew="Bot League",record="CPU",history={}}
    end
    if #s.f==2 then start(s) else phase(s,"Queue",90) end
end
local function lastTopic(s)
    if s.last and s.last.topic==7 then return groups[s.last.sub] end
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
    s.pending={line=line,offset=offset,cheers={},wacks={},audience=table.clone(s.watch)}
    s.drop={spec=spec,at=now()+R.lead,side=side,block=s.focus>=3,froze=line.timeout,ai=line.ai}
    local previous,own=s.delivery,a.delivery
    s.drop.topic=line.topic
    s.drop.detail=line.sub
    s.drop.culture=line.culture
    local take=Sheet.get(spec,line.culture)
    s.pending.choreography=take and take.chant
    s.drop.direction=D.vary(D.plan(spec,line.prop),previous,own)
    s.delivery,a.delivery=s.drop.direction,s.drop.direction
    if a.p and not line.timeout then
        C.first(a.p,s.drop.at)
        local q=C.get(a.p)
        q.lines+=1
        q.xp+=5
        if math.abs(offset)<=.120 then q.timed+=1 end
        if s.turn>1 and (line.kind==7 or line.topic==6) then
            q.counters+=1
            if q.counters==1 then C.metric(a.p,"FirstCounter") end
        end
        local _,week=S.current()
        if line.weekly and q.week~=week then
            q.week=week
            q.xp+=10
            s.drop.bonus=true
            C.metric(a.p,"WeeklyLine")
        end
        send(a.p,"Profile",q)
    end
    -- Resolve reactions after the audience window. Automated noise never contributes to scoring.
    s.pending.reply=s.drop.at+spec.durationMs/1000+.06
    phase(s,"Drop",R.lead+spec.durationMs/1000+1.86)
    cast(s,"Bar",s.drop)
    if R.useAI then
        local packet=s.drop
        task.spawn(function()
            local ok,direction=pcall(Director.read,packet.direction)
            if s.drop~=packet or s.phase~="Drop" then return end
            if ok and direction and now()<packet.at+.15 then
                packet.direction=D.vary(direction,previous,own,packet.direction)
                s.delivery,a.delivery=packet.direction,packet.direction
                cast(s,"Direction",direction)
                C.metric(a.p,"DirectionAI")
            else C.metric(a.p,"DirectionLocal") end
        end)
    end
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
    if not human and (s.demo or math.random(3)==1) then
        line=Culture.line(math.random(10000),s.f[s.active].kind)
        line.tier=level
    end
    if not human then
        -- An answer swapping a single topic name can still repeat the whole punchline.
        local openers,closers={},{}
        local function parts(text)
            return text:match("^[^,]+") or text,text:match(", (.+)$") or text
        end
        for _,mc in ipairs(s.f) do
            for _,row in ipairs(mc.history) do
                local intro,payoff=parts(row.text)
                openers[intro],closers[payoff]=true,true
            end
        end
        local intro,payoff=parts(line.text)
        if openers[intro] or closers[payoff] then
            -- Six distinct rhyme groups guarantee a fresh pair after at most five previous bars.
            for _,candidate in ipairs(Culture.draw(6,s.f[s.active].kind)) do
                intro,payoff=parts(candidate.text)
                if not openers[intro] and not closers[payoff] then
                    line=candidate
                    line.tier=level
                    break
                end
            end
        end
    end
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
    if s.turn<R.rounds*2 then return nextTurn(s) end
    for p in pairs(s.watch) do
        if dist(p,s)<=R.venues[s.i].radius and R.eligible(s.seen[p] or 0,now()-s.matchStart) then s.ballots[p]=true end
    end
    if next(s.ballots) then phase(s,"Vote",15) else finish(s) end
end
local function leave(p,back)
    local s=member[p]
    if not s then return end
    if s.phase~="Result" then C.metric(p,s.watch[p] and "LeftCrowd" or "EarlyExit") end
    if s.watch[p] then detach(p,back) board() return end
    if s.phase=="Result" then detach(p,back) return end
    for guest in pairs(s.clients) do if guest~=p then send(guest,"Notice","Battler left. Stage reset.") end end
    reset(s)
end
local function command(p,cmd,x,y)
    local t=now()
    local r=rate[p]
    if not r or t-r.start>1 then r={start=t,n=0} rate[p]=r end
    r.n+=1
    if r.n>14 then return end
    if cmd=="Board" then send(p,"Profile",C.get(p)) board(p) return end
    if p.Presence~=Enum.PlayerPresence.Connected then return end
    if not C.ready(p) then return send(p,"Notice","Loading your record. Try again in a moment.") end
    if cmd=="Equip" and not member[p] and idx(x,#S.looks) and C.equip(p,x) then
        send(p,"Profile",C.get(p))
        return
    end
    if cmd=="Look" and not member[p] and idx(x,2) and p.SetAttribute then p:SetAttribute("EncoreLook",x) return end
    if cmd=="Roam" and not member[p] then
        if x==true then roaming[p]=true else roaming[p]=nil unlisten(p) end
        return
    end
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
    if s.phase=="Result" and cmd=="Rematch" and side>0 then
        s.again[p]=true
        for _,f in ipairs(s.f) do
            if f.p and member[f.p]~=s then return send(p,"Rematch","Your rival left the stage.") end
            if f.p and not s.again[f.p] then
                send(f.p,"Rematch","Rival wants a rematch!")
                return send(p,"Rematch","Waiting for your rival...")
            end
        end
        for _,f in ipairs(s.f) do
            if f.p then
                local q=C.get(f.p)
                q.rematches+=1
                send(f.p,"Profile",q)
                C.metric(f.p,"Rematch")
            end
        end
        for watcher in pairs(s.watch) do C.metric(watcher,"WatchedRematch") end
        start(s)
    elseif s.phase=="Vote" and cmd=="Vote" and idx(x,2) and s.ballots[p] and not s.voted[p] then
        s.voted[p]=true
        s.votes[x]+=1
        local q=C.get(p)
        q.votes+=1
        q.xp+=5
        send(p,"Profile",q)
        C.metric(p,"Vote")
        update(s,p)
    elseif s.phase=="Pick" and side==s.active then
        if cmd=="Culture" and idx(x,6) and s.requests<24 then
            s.requests+=1
            s.options=Culture.draw(x,s.f[side].kind)
            send(p,"Choices",s.options)
        elseif cmd=="Topic" and idx(x,6) and idx(y,#Topics[x]-2) and s.requests<24 then
            s.requests+=1
            local list=options(s,x,y)
            table.insert(list,G.bonus(x,y,s.f[side].kind,S.current()))
            if x==3 and y==3 then table.insert(list,G.arrange(3,3,s.f[side].kind,nil,"213")) list[#list].ai=nil end
            s.options=list
            send(p,"Choices",list)
            if #list<6 and s.requests<=2 and R.useAI then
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
    elseif (cmd=="Cheer" or cmd=="Wack") and s.phase=="Drop" and s.pending.audience[p] and not s.pending.cheers[p] and not s.pending.wacks[p]
        and t>=s.drop.at and t<=s.drop.at+1.5 and dist(p,s)<=R.venues[s.i].radius then
        C.metric(p,cmd)
        if cmd=="Wack" then
            s.pending.wacks[p]=true
            cast(s,"Wack",count(s.pending.wacks))
            return
        end
        local q=C.get(p)
        q.cheers+=1
        send(p,"Profile",q)
        s.pending.cheers[p]=true
        cast(s,"Cheer",count(s.pending.cheers))
    end
end
-- Idle exhibitions run only within earshot. A real queue takes priority.
local function exhibition(s)
    s.demo=true
    s.level=3
    for i=1,2 do
        s.f[i]={name=i==1 and "Tempo" or "Static",entry=math.random(12),style=i==1 and 4 or 7,
            kind=3,city="The Loop",crew="House",record="Showcase",look=i==1 and 3 or 5,history={}}
    end
    start(s)
    nextTurn(s)
    auto(s)
end
local function step(s,t,dt)
    if s.phase=="Open" then return end
    for p in pairs(s.watch) do
        if dist(p,s)>R.venues[s.i].hard then detach(p,false) board()
        elseif s.matchStart and dist(p,s)<=R.venues[s.i].radius then s.seen[p]=(s.seen[p] or 0)+dt end
    end
    if s.phase=="Drop" and s.pending.reply and not s.pending.chant and t>s.drop.at+1.5 then
        local h=s.pending
        local negative=count(h.wacks)>count(h.audience)*.5
        local funny=s.drop.direction.mood==2 or h.line.topic==5
        local response=negative and 6 or count(h.cheers)>0 and 1 or h.choreography or funny and 3 or h.line.tier>=4 and 2 or 4
        if response==s.lastReply and not negative then response=response==1 and 5 or 1 end
        h.chant=response
        cast(s,"WarmChant",response)
    end
    if s.phase=="Drop" and s.pending.reply and t>=s.pending.reply and s.pending.chant then
        local response=s.pending.chant
        s.pending.reply=nil
        s.lastReply=response
        s.drop.reaction=response
        cast(s,"Reaction",{id=s.drop.spec.barId,index=response})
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
    C.start(send)
    local function bind(p)
        C.open(p,send)
        p.CharacterRemoving:Connect(function() leave(p,false) end)
    end
    Players.PlayerAdded:Connect(bind)
    for _,p in ipairs(Players:GetPlayers()) do bind(p) end
    Players.PlayerRemoving:Connect(function(p)
        leave(p,false)
        rate[p],nearby[p],roaming[p]=nil,nil,nil
        for _,s in ipairs(stages) do s.invited[p],s.seen[p],s.ballots[p]=nil,nil,nil end
        C.close(p)
    end)
    wire.OnServerEvent:Connect(command)
    local elapsed,lastNear=0,0
    Run.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.05 then return end
        local t=now()
        for _,s in ipairs(stages) do step(s,t,elapsed) end
        if t-lastNear>.14 then
            lastNear=t
            for p in pairs(roaming) do
                local pick
                for i=1,3 do
                    local s=stages[i]
                    if s.phase~="Queue" and dist(p,s)<(nearby[p]==s and 44 or 39) then
                        if s.phase=="Open" then exhibition(s) end
                        pick=s break
                    end
                end
                if nearby[p]~=pick then
                    unlisten(p)
                    if pick then
                        nearby[p]=pick
                        update(pick,p)
                        if pick.phase=="Drop" then send(p,"NearBar",pick.drop) end
                    end
                end
            end
            for _,stage in ipairs(stages) do
                if stage.demo then
                    local active=false
                    for _,v in pairs(nearby) do if v==stage then active=true break end end
                    if not active and t-stage.matchStart>10 then reset(stage) end
                end
            end
        end
        elapsed=0
    end)
end
return M
