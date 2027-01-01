-- Run in the Client Command Bar while at the stage picker. Leaves no permanent changes.
local sound=game:GetService("SoundService")
local run=game:GetService("RunService")
local meter=sound:WaitForChild("BarbreakMeter",10)
assert(meter,"Wait for the game to start in a client session")
local pool={}
for _,p in ipairs(workspace.LocalShow:GetChildren()) do
    if p.Name:match("^Ink%d+$") then table.insert(pool,p) end
end
assert(#pool==120)
local samples,zero,minimum,peak=0,0,1,0
local connection=run.RenderStepped:Connect(function()
    local rms=meter.RmsLevel
    samples+=1
    if rms<=0 then zero+=1 end
    minimum=math.min(minimum,rms)
    local visible=0
    for _,p in ipairs(pool) do if p.Transparency<1 then visible+=1 end end
    peak=math.max(peak,visible)
end)
task.delay(120,function()
    connection:Disconnect()
    print(string.format("BARBREAK | %d samples | %d zero | min %.7f | peak %d/120",samples,zero,minimum,peak))
end)
