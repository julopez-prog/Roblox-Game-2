-- Studio client only. Capture actual frame intervals and the music output during a tour.
local run=game:GetService("RunService")
assert(run:IsClient() and run:IsStudio())
local S=game.SoundService
local bus=S:WaitForChild("MusicBus")
local probe=Instance.new("AudioAnalyzer",S)
probe.SpectrumEnabled=false
local wire=Instance.new("Wire",probe)
wire.SourceInstance=bus
wire.TargetInstance=probe
local value=Instance.new("StringValue",game.Players.LocalPlayer.PlayerGui)
value.Name="FrameSample"
local names={"RoundhouseMenu","Turnstile","Skyline","AfterHours"}
local t0=os.clock()
local dts={}
local silence=0
local stats={tracks={},silent=0,longest=0,frames=0,over33=0}
local c
c=run.RenderStepped:Connect(function(dt)
    table.insert(dts,dt*1000)
    for _,key in ipairs(names) do
        local track=S:FindFirstChild(key)
        if track and track.IsPlaying and track.Volume>.25 then
            stats.tracks[key]=(stats.tracks[key] or 0)+1
        end
    end
    if dt>1/30 then stats.over33+=1 end
    if probe.RmsLevel<.00001 then
        stats.silent+=1
        silence+=dt
        stats.longest=math.max(stats.longest,silence)
    else silence=0 end
    stats.frames+=1
    local elapsed=os.clock()-t0
    if stats.frames%60==0 or elapsed>=138 then
        local sorted=table.clone(dts)
        table.sort(sorted)
        stats.p50=sorted[math.ceil(#sorted*.50)]
        stats.p95=sorted[math.ceil(#sorted*.95)]
        stats.p99=sorted[math.ceil(#sorted*.99)]
        stats.seconds=elapsed
        stats.viewport=tostring(workspace.CurrentCamera.ViewportSize)
        value.Value=game.HttpService:JSONEncode(stats)
        if elapsed>=138 then c:Disconnect() probe:Destroy() end
    end
end)
