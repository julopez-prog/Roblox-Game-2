-- Studio only. Paste once into the CLIENT Command Bar in a fresh solo Play session.
-- Quick solo dojo. Select the top card in Places, Animals and Online on the three player turns.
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
local t0=os.clock()
local listener=r.OnClientEvent:Connect(function(e,d)
 if e=="State" then
    add(d.phase..d.turn)
    if d.phase=="Pick" and d.active==1 then
        k+=1
        if k<=3 then task.delay(.54,function() r:FireServer("Culture",k*2-1) end) end
    end
    if d.result then add(game.HttpService:JSONEncode(d.result)) end
 elseif e=="Choices" then
    add("choices "..#d)
    if k<=3 then task.delay(1.7,function() r:FireServer("Fire",1,d[1].text) end) end
 elseif e=="Bar" then
    add("gesture"..d.direction.beats[1].move.." "..d.spec.text.." "..d.direction.mood.." "..(d.direction.prop or "normal"))
    task.delay(1.97,function() add("TTS "..tostring(s["MC"..d.side].IsPlaying).." pitch "..math.round(s.DeliveryPitch.Pitch*100)/100) end)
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
    if frames%6==0 then
        local n=0
        if workspace:FindFirstChild("LocalShow") then for _,v in workspace.LocalShow:GetChildren() do if v.Name:sub(1,3)=="Ink" and v.Transparency<1 then n+=1 end end end
        peak=math.max(n,peak)
        a.Value=string.format("%.1f s / %d frames / %.2f FPS / %d silent / min %.6f / peak %d / bass %d tts %d",os.clock()-t0,frames,frames/(os.clock()-t0),silent,low,peak,bass,tts)
    end
    if os.clock()-t0>=65 then
        connection:Disconnect()
        listener:Disconnect()
        print(log.Value)
        print(a.Value)
        assert(log.Value:find("Result6"),"No verdict within 65 seconds")
    end
end)
r:FireServer("Join",4,{mode="bot",level=3,style=4,kind=3,entry=12,crew=2,city=3,quick=true})
return "test started"
