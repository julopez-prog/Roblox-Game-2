-- Studio-only driver. Inserted after the real HUD startup for the client test.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local test=game.ReplicatedStorage:WaitForChild("SessionQA")
local r=game.ReplicatedStorage.BarBreak:WaitForChild("Battle")
local S=game.SoundService
local Run=game:GetService("RunService")
local result={bars=0,shown=0,voices=0,chants=0,expected=0,replies=0,boo={},host1=false,host2=false,
    music=0,frames=0,meter=0,front=false,walk=false,refined=0,missing={},errors=0,pluginIconWarnings=0,rateWarnings=0}
local role,turn,bar,shot,said,crying,first,played,finish
local story=require(game.ReplicatedStorage.BarBreak.Story)
local probe=Instance.new("AudioAnalyzer",S)
probe.SpectrumEnabled=false
local wire=Instance.new("Wire",probe)
wire.SourceInstance=S:WaitForChild("MusicBus")
wire.TargetInstance=probe
result.signal=0
result.faces=0
local function play(i)
    role=i
    result.role=i
    if i<3 then r:FireServer("Join",1,{mode="duel",level=3,kind=8,style=2,crew=i,city=i,entry=i,avatar=i,tone=i,praise=4})
    else r:FireServer("Join",1,{mode="watch"}) end
end
test.OnClientEvent:Connect(function(_,i) play(i) end)
local series={{3,3,6},{1,4,1},{5,1,1},{2,1,1},{4,1,1},{6,2,1}}
local function report()
    if first then result.elapsed=math.floor(os.clock()-first) end
    result.score=finish
    test:FireServer(finish and "result" or "progress",result)
end
game:GetService("LogService").MessageOut:Connect(function(m,k)
    if m:find("Rate limited by the client",1,true) or m:find("Failed to load sound",1,true) then result.rateWarnings+=1 end
    if m:find("Unable to load plugin icon",1,true) then result.pluginIconWarnings+=1 return end
    if k==Enum.MessageType.MessageError then result.errors+=1 result.lastError=m:sub(1,160) end
end)
Run.RenderStepped:Connect(function()
    if not role or finish then return end
    if S.Host1.IsPlaying then result.host1=true result.intro1=S.Host1.Text:find("microphones")~=nil end
    if S.Host2.IsPlaying then result.host2=true result.intro2=S.Host2.Text:find("microphones")~=nil end
    if workspace:FindFirstChild("StreetMC_"..p.UserId) then result.walk=true end
    local stage=workspace:FindFirstChild("LocalShow")
    if stage and turn and turn>0 and result.faces<6 then
        local count=0
        for _,obj in ipairs(stage:GetChildren()) do
            if obj.Name=="FanFace" and obj:GetAttribute("Spectator")~=nil then count+=1 end
        end
        result.faces=math.max(result.faces,count)
        result.front=result.faces>0
    end
    if not bar then return end
    local age=workspace:GetServerTimeNow()-bar.at
    if age<0 then return end
    local v=S["MC"..bar.side]
    if not said and v.IsPlaying and v.Volume>0 then said=true result.voices+=1 end
    if crying and S["Shout"..crying].IsPlaying and S.CrowdBus.Volume>0 then crying=nil result.chants+=1 end
    if stage and stage:GetAttribute("BarId")==bar.spec.barId then
        local k=stage:GetAttribute("Clause")
        if k and not shot[k] then
            shot[k]=true
            result.shown+=1
            if turn==1 then result["case"..k]=stage:GetAttribute("Scene") end
        end
    end
    result.frames+=1
    if probe.RmsLevel>.00001 then result.signal+=1 end
    if S.MusicBus.Volume>0 and ((S:FindFirstChild("Turnstile") and S.Turnstile.IsPlaying) or S["808"].IsPlaying) then result.music+=1 end
    if S.BarbreakMeter.RmsLevel>0 then result.meter+=1 end
end)
r.OnClientEvent:Connect(function(e,d)
    if not role then return end
    if e=="State" or e=="NearState" then
        first=first or os.clock()
        turn=d.turn
        if d.phase~="Drop" and bar then
            if not said then table.insert(result.missing,bar.spec.barId) end
            bar=nil
            report()
        end
        if d.phase=="Pick" and d.side==d.active and d.side>0 then
            played=false
            task.delay(.51,function()
                if series[turn] then r:FireServer("Topic",series[turn][1],series[turn][2])
                else r:FireServer("Culture",turn-6) end
            end)
        elseif d.phase=="Vote" and role>=3 and d.eligible then r:FireServer("Vote",2)
        elseif d.phase=="Result" and not finish then
            finish=d.result.winner
            result.votes=d.result.votes
            report()
        end
    elseif e=="Choices" and not played then
        played=true
        local i=series[turn] and series[turn][3] or 1
        task.delay(.72,function() r:FireServer("Fire",i,d[i].text) end)
    elseif e=="Bar" or e=="NearBar" then
        bar,shot,said=d,{},false
        result.bars+=1
        result.expected+=#d.spec.beats
        for _,cue in ipairs(story.plan(d.spec,d.culture)) do assert(cue.explicit,cue.word) end
        if role>=3 then
            task.delay(math.max(0,d.at-workspace:GetServerTimeNow()+.59),function() r:FireServer(turn==4 and "Wack" or "Cheer") end)
        end
    elseif e=="Reaction" or e=="NearReaction" then
        crying=d.index
        result.replies+=1
        if crying==6 then table.insert(result.boo,turn) end
    elseif e=="Direction" or e=="NearDirection" then result.refined+=1 end
end)
repeat task.wait(.25) until p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Presence==Enum.PlayerPresence.Connected
task.wait(1)
test:FireServer("ready")
