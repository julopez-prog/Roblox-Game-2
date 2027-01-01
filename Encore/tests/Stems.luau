-- Paste in a fresh Studio Client command bar. Run StoryReel in the server within 30 seconds.
-- No recording is written. Probe each output stem separately so room tone cannot hide missing speech.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsClient())
local S=game:GetService("SoundService")
local player=game.Players.LocalPlayer
local stage=player.PlayerGui:WaitForChild("BARBREAK")
local result=Instance.new("StringValue")
result.Name="StemCheck"
result.Parent=stage
local names={"HostBus","DeliveryPitch","CrowdBus","Bed","MusicBus","Transient"}
local analyzers,wires,stats={},{},{}
for _,name in ipairs(names) do
    local a=Instance.new("AudioAnalyzer")
    a.SpectrumEnabled=false
    a.Name="QA_"..name
    a.Parent=S
    local w=Instance.new("Wire")
    w.SourceInstance=S:WaitForChild(name)
    w.TargetInstance=a
    w.Parent=a
    analyzers[name]=a
    stats[name]={peak=0,samples=0}
    table.insert(wires,w)
end
local t0=os.clock()
local count=0
local hook
hook=Run.RenderStepped:Connect(function()
    count+=1
    for name,a in pairs(analyzers) do
        local row=stats[name]
        local rms=a.RmsLevel
        row.peak=math.max(row.peak,rms)
        if rms>0.00001 then row.samples+=1 end
    end
    if count%6==0 then result.Value=game.HttpService:JSONEncode(stats) end
    if os.clock()-t0>45 then
        hook:Disconnect()
        for _,a in pairs(analyzers) do a:Destroy() end
        print(result.Value)
    end
end)
