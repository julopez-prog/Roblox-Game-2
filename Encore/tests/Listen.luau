-- Studio-only tour listener. BuildTour injects this after the real HUD starts.
local R=game:GetService("RunService")
assert(R:IsStudio() and R:IsClient())
local S=game.SoundService
local p=game.Players.LocalPlayer
local map=require(game.ReplicatedStorage.BarBreak.Rules).stageMusic
local stamp=Instance.new("StringValue")
stamp.Name="TourCheck"
stamp.Parent=p.PlayerGui
local data={runs={},entries={},replies={},animations={},stages={},shots={},peaks={},
    hosts=0,lines=0,expected=0,errors=0,overlaps=0,tracks={},crowd={},lipPeak=0}
local function save() stamp.Value=game.HttpService:JSONEncode(data) end
local probes={}
local function connect(name)
    local source=assert(S:FindFirstChild(name),"Missing audio node "..name)
    local probe=Instance.new("AudioAnalyzer")
    probe.SpectrumEnabled=false
    probe.Parent=S
    local wire=Instance.new("Wire")
    wire.SourceInstance=source
    wire.TargetInstance=probe
    wire.Parent=probe
    probes[name]=probe
end
for _,name in {"HostBus","DeliveryPitch","CrowdBus","MusicBus","Transient"} do connect(name) end
for i=1,6 do connect("Shout"..i) end
for _,name in map do
    if S:FindFirstChild(name) then connect(name) end
end
local run,phase,seen,initial
local function peak(key,value)
    run[key]=math.max(run[key] or 0,value)
end
local event=game.ReplicatedStorage.BarBreak.Battle.OnClientEvent:Connect(function(e,d)
    if e=="State" then
        phase=d.phase
        if phase=="Walkout" then
            run={stage=d.i,first=d.fighters[1].entry,second=d.fighters[2].entry,scenes={}}
            table.insert(data.runs,run)
            table.insert(data.entries,run.first)
            table.insert(data.entries,run.second)
            seen={}
            initial=nil
        end
    elseif e=="Bar" and run then
        run.side=d.side
        run.id=d.spec.barId
        data.expected+=#d.spec.beats
    elseif e=="Reaction" and run and d.id==run.id then
        run.reaction=d.index
        if S.MC1.IsPlaying or S.MC2.IsPlaying then run.lateVoice=true end
    elseif e=="Exit" then
        run=nil
        save()
    end
end)
local log=game.LogService.MessageOut:Connect(function(m,k)
    if m:find("Failed to load sound",1,true) then
        data.audioWarnings=(data.audioWarnings or 0)+1
        if run then run.audioWarning=phase end
    end
    if k==Enum.MessageType.MessageError and not m:find("plugin icon") then data.errors+=1 end
end)
local loop=R.RenderStepped:Connect(function()
    if not run then return end
    for name,probe in probes do
        data.peaks[name]=math.max(data.peaks[name] or 0,probe.RmsLevel)
    end
    data.lipPeak=math.max(data.lipPeak,S.LipLevel.RmsLevel)
    local song=S:FindFirstChild(map[run.stage])
    local music=0
    if song and song.IsPlaying and song.Volume>.7 then
        run.track=song.Name
        data.tracks[song.Name]=true
        music=math.min(probes[song.Name].RmsLevel,probes.MusicBus.RmsLevel)
        peak("music",music)
    end
    for _,name in {"Cheers","Roar","Murmur","Laugh"} do
        local clip=S:FindFirstChild(name)
        if clip and clip.IsPlaying then
            data.crowd[name]=true
            if run.reaction and name~="Murmur" then
                if run.layer and run.layer~=name then run.wrongLayer=true end
                run.layer=name
            end
        end
    end
    if phase=="Walkout" then
        for i=1,2 do
            local host=S["Host"..i]
            if host.IsPlaying then
                if not seen[i] then data.hosts+=1 seen[i]=true end
                if ui.s.fighters[i].hostLine then run["alternate"..i]=true end
                if ui.introText and ui.introText.Text==host.Text then run["caption"..i]=true end
                peak("host"..i,probes.HostBus.RmsLevel)
            end
        end
        return
    end
    if not run.side or phase~="Drop" then return end
    local view=ui.view
    local cam=workspace.CurrentCamera
    if run.reaction then
        local k=run.reaction
        if S["Shout"..k].IsPlaying then
            if not run.overlap and (S.MC1.IsPlaying or S.MC2.IsPlaying) then
                run.overlap=true
                data.overlaps+=1
            end
            if not run.shout then table.insert(data.replies,k) end
            run.shout=k
            peak("chant",probes["Shout"..k].RmsLevel)
            peak("crowd",probes.CrowdBus.RmsLevel)
        end
        if view.room.call.Visible and view.room.cry==k and view.room.crowd[2].speaking then
            run.crowdMotion=true
        end
        if not ui.slate.Visible and cam.CFrame.Y<100 and view.fx.n==0 then run.returned=true end
        return
    end
    if S["MC"..run.side].IsPlaying then
        if not seen.line then
            seen.line=true
            data.lines+=1
            table.insert(data.stages,run.stage)
        end
        peak("voice",probes.DeliveryPitch.RmsLevel)
        if probes.DeliveryPitch.RmsLevel>.00001 then peak("musicUnderVoice",music) end
        run.pitchLow=math.min(run.pitchLow or math.huge,S.DeliveryPitch.Pitch)
        peak("pitchHigh",S.DeliveryPitch.Pitch)
    end
    local show=view.show
    if show.Parent~=workspace or show:GetAttribute("BarId")~=run.id or not ui.slate.Visible then return end
    peak("effect",probes.Transient.RmsLevel)
    local j=show:GetAttribute("Clause")
    if j and j==#run.scenes+1 then
        local scene=show:GetAttribute("Scene")
        table.insert(run.scenes,scene)
        table.insert(data.animations,scene)
        if j==1 then
            run.guide=show:GetAttribute("GuideId") or "missing"
            run.signature=show:GetAttribute("Signature")
            table.insert(data.shots,run.guide)
        end
    end
    local onSet=#data.runs==1 or #data.runs>4
    local mic=view.rigs[run.side].mic.Position
    initial=initial or mic
    if (mic-initial).Magnitude>.05 then run.motion=true end
    if view.fx.n>0 and view.fx.n<200 and (cam.CFrame.Y>100)==onSet
        and cam.CameraType==Enum.CameraType.Scriptable then
        local _,left=cam:WorldToViewportPoint(view.rigs[1].mouth.Position)
        local _,right=cam:WorldToViewportPoint(view.rigs[2].mouth.Position)
        if left and right then run.framed=true end
    end
end)
local finished=false
local function finish(reason)
    if finished then return end
    finished=true
    event:Disconnect()
    loop:Disconnect()
    log:Disconnect()
    for _,probe in probes do probe:Destroy() end
    data.result,data.issues=verdict(data)
    if reason then data.result="CHECK" table.insert(data.issues,reason) end
    save()
    print("BARBREAK_TOUR",stamp.Value)
    ui:toast("Tour "..data.result.."   /   See Output for details")
end
ready.OnClientEvent:Once(function() finish() end)
task.delay(160,function() finish("tour timeout") end)
ready:FireServer()
