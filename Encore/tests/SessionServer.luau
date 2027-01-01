-- Install only for a four-client StudioTestService session. Never included in the place.
assert(game:GetService("RunService"):IsStudio())
local service=game:GetService("StudioTestService")
local players=game:GetService("Players")
local remote=Instance.new("RemoteEvent")
remote.Name="SessionQA"
remote.Parent=game.ReplicatedStorage
local ready,byPlayer,results={},{},{}
local function finish(msg)
    service:EndTest(game.HttpService:JSONEncode({ready=#ready,reason=msg,clients=results}))
end
task.delay(275,function() finish("timeout") end)
local function start()
    print("Encore QA has four ready clients")
    for i=1,2 do remote:FireClient(ready[i],"play",i) task.wait(1) end
    remote:FireClient(ready[3],"watch",3)
    local root=ready[4].Character.HumanoidRootPart
    root.CFrame=CFrame.new(0,4,-44)
    remote:FireClient(ready[4],"street",4)
end
remote.OnServerEvent:Connect(function(p,kind,data)
    if kind=="ready" and not byPlayer[p] then
        table.insert(ready,p)
        byPlayer[p]=#ready
        print("Encore ready",#ready)
        if #ready==4 then task.spawn(start) end
    elseif byPlayer[p] and kind=="result" then
        results[tostring(byPlayer[p])]=data
        for i=1,4 do if not results[tostring(i)] then return end end
        task.delay(.8,function() finish("verdict") end)
    elseif kind=="progress" then
        results[tostring(byPlayer[p])]=data
    end
end)
