-- Studio only. Paste once into the CLIENT Command Bar in a fresh solo Play session.
-- Quick solo dojo. Set clickToJoin to true to start via the Quick Battle button.
local clickToJoin=false
-- See PlayerGui.BARBREAK.Log and Meter. A Bar line describes its initial plan.
-- Any following AI entry replaces it. A speech sample reports playback 1.97 s after receipt.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and #game.Players:GetPlayers()==1)
local player=game.Players.LocalPlayer
local root=player.PlayerGui:WaitForChild("BARBREAK")
local r=game.ReplicatedStorage.BarBreak.Battle
local s=game.SoundService
local log=Instance.new("StringValue",root) log.Name="Log"
local function add(line) log.Value..=line.." / " end
local k=0
local audit=Instance.new("StringValue",root) audit.Name="QuickCheck"
local stats={bars={},errors=0,warnings=0}
local active
local function save() audit.Value=game.HttpService:JSONEncode(stats) end
local logHook=game.LogService.MessageOut:Connect(function(m,kind)
    if kind==Enum.MessageType.MessageError then stats.errors+=1 end
    if m:find("Failed to load sound",1,true) then stats.warnings+=1 end
end)
local t0=os.clock()
local joined
local listener=r.OnClientEvent:Connect(function(e,d)
 if e=="State" then
    if d.phase=="Walkout" then joined=os.clock() end
    active=nil
    stats.stage=d.i
    stats.phase=d.phase
    stats.turn=d.turn
    save()
    add(d.phase..d.turn)
    if d.phase=="Pick" and d.active==1 then
        k+=1
        if k<=6 then task.delay(.54,function() r:FireServer("Culture",({1,3,5,2,4,6})[k]) end) end
    end
    if d.result then add(game.HttpService:JSONEncode(d.result)) end
 elseif e=="Choices" then
    add("choices "..#d)
    if k<=6 then task.delay(1.7,function() r:FireServer("Fire",1,d[1].text) end) end
 elseif e=="Bar" then
    active={side=d.side,id=d.spec.barId,expected=#d.spec.beats,shown=0}
    table.insert(stats.bars,active)
    add("gesture"..d.direction.beats[1].move.." "..d.spec.text.." "..d.direction.mood.." "..(d.direction.prop or "normal"))
    task.delay(1.97,function() add("TTS "..tostring(s["MC"..d.side].IsPlaying).." pitch "..math.round(s.DeliveryPitch.Pitch*100)/100) end)
 elseif e=="Reaction" and active and d.id==active.id then
    active.reply=d.index
    active.lateVoice=s.MC1.IsPlaying or s.MC2.IsPlaying
 elseif e=="Direction" then add("AI "..d.mood..":"..d.beats[1].move) end
end)
local a=Instance.new("StringValue",root) a.Name="Meter"
local frames,silent,low,bass,peak,tts=0,0,1,0,0,0
local connection
connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
    frames+=1
    local x=s.BarbreakMeter.RmsLevel
    low=math.min(x,low)
    if x==0 then silent+=1 end
    if s["808"].IsPlaying then bass+=1 end
    if s.MC1.IsPlaying or s.MC2.IsPlaying then tts+=1 end
    if active then
        local show=workspace:FindFirstChild("LocalShow")
        if show and show:GetAttribute("BarId")==active.id then
            active.guide=show:GetAttribute("GuideId")
            if show:GetAttribute("Clause")==active.shown+1 then active.shown+=1 end
        end
        if s["MC"..active.side].IsPlaying and s.LipLevel.RmsLevel>.00001 then active.voice=true end
        if active.reply and s["Shout"..active.reply].IsPlaying then
            active.chant=true
            if s.MC1.IsPlaying or s.MC2.IsPlaying then active.overlap=true end
        end
    end
    if frames%6==0 then
        local n=0
        if workspace:FindFirstChild("LocalShow") then for _,v in workspace.LocalShow:GetChildren() do if v.Name:sub(1,3)=="Ink" and v.Transparency<1 then n+=1 end end end
        peak=math.max(n,peak)
        a.Value=string.format("%.1f s / %d frames / %.2f FPS / %d silent / min %.6f / peak %d / bass %d tts %d",os.clock()-t0,frames,frames/(os.clock()-t0),silent,low,peak,bass,tts)
    end
    if stats.phase=="Result" or os.clock()-(joined or t0)>=180 then
        connection:Disconnect()
        listener:Disconnect()
        logHook:Disconnect()
        save()
        print(log.Value)
        print(a.Value)
        assert(log.Value:find("Result12"),"No verdict within 180 seconds")
        assert(stats.turn==12 and #stats.bars==12 and stats.errors==0,"Incomplete match or client errors")
        for i,bar in ipairs(stats.bars) do
            assert(bar.guide and bar.expected==bar.shown,"Incomplete animation at turn "..i)
            assert(bar.voice and bar.chant and not bar.overlap,"Voice or crowd failure at turn "..i)
        end
    end
end)
if not clickToJoin then r:FireServer("Join",4,{mode="bot",level=3,style=4,kind=3,entry=12,crew=2,city=3,quick=true}) end
return "test started"
