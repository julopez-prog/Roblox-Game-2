-- Studio Play only. Pair with StageTour in the server command bar.
local R=game:GetService("RunService")
assert(R:IsStudio() and R:IsClient())
local S=game.SoundService
local data={entries={},replies={},animations={},stages={},hosts=0,lines=0,expected=0,errors=0,overlaps=0,tracks={},crowd={},lipPeak=0}
local p=game.Players.LocalPlayer
local stamp=Instance.new("StringValue",p.PlayerGui)
stamp.Name="TourCheck"
local map=require(game.ReplicatedStorage.BarBreak.Rules).stageMusic
local current,side,index,started,shot
data.shots={}
local function save() stamp.Value=game.HttpService:JSONEncode(data) end
local event=game.ReplicatedStorage.BarBreak.Battle.OnClientEvent:Connect(function(e,d)
    if e=="State" then
        current=d
        started={}
        if d.phase=="Walkout" then
            table.insert(data.entries,d.fighters[1].entry)
            table.insert(data.entries,d.fighters[2].entry)
        end
    elseif e=="Bar" then
        side=d.side
        shot={}
        data.expected+=#d.spec.beats
        index=d.spec.barId
    elseif e=="Reaction" then
        started.reply=d.index
        if S.MC1.IsPlaying or S.MC2.IsPlaying then data.overlaps+=1 end
    elseif e=="Exit" then current=nil side=nil save() end
end)
local log=game.LogService.MessageOut:Connect(function(m,k)
    if k==Enum.MessageType.MessageError and not m:find("plugin icon") then data.errors+=1 end
end)
local loop=R.RenderStepped:Connect(function()
    if not current then return end
    data.lipPeak=math.max(data.lipPeak,S.LipLevel.RmsLevel)
    local song=S:FindFirstChild(map[current.i])
    if song and song.IsPlaying and song.Volume>.7 then data.tracks[song.Name]=true end
    for _,name in {"Cheers","Roar","Murmur","Laugh"} do
        if S:FindFirstChild(name) and S[name].IsPlaying then data.crowd[name]=true end
    end
    for i=1,2 do
        if S["Host"..i].IsPlaying and not started[i] then
            data.hosts+=1 started[i]=true
        end
    end
    if not side then return end
    if not started.line and S["MC"..side].IsPlaying then
        started.line=true
        data.lines+=1
        table.insert(data.stages,current.i)
    end
    local k=started.reply
    if k and S["Shout"..k].IsPlaying then table.insert(data.replies,k) started.reply=nil end
    local show=workspace:FindFirstChild("LocalShow")
    if show and show:GetAttribute("BarId")==index then
        local j=show:GetAttribute("Clause")
        if j and not shot[j] then
            shot[j]=true table.insert(data.animations,show:GetAttribute("Scene"))
            if j==1 then table.insert(data.shots,show:GetAttribute("GuideId") or "missing") end
        end
    end
end)
task.delay(160,function() event:Disconnect() loop:Disconnect() log:Disconnect() save() end)
