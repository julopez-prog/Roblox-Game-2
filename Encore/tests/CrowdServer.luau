-- Install only for a crowd StudioTestService session. Never included in the place.
assert(game:GetService("RunService"):IsStudio())
local total=8
local service=game:GetService("StudioTestService")
local players=game:GetService("Players")
local remote=Instance.new("RemoteEvent")
remote.Name="SessionQA"
remote.Parent=game.ReplicatedStorage
local ready,byPlayer,results={},{},{}
local function finish(msg)
    service:EndTest(game.HttpService:JSONEncode({ready=#ready,reason=msg,clients=results}))
end
task.delay(375,function() finish("timeout") end)
local function start()
    print("Encore QA has full room")
    for i=1,2 do remote:FireClient(ready[i],"play",i) task.wait(1) end
    for i=3,total do remote:FireClient(ready[i],"watch",i) end
end
remote.OnServerEvent:Connect(function(p,kind,data)
    if kind=="ready" and not byPlayer[p] then
        table.insert(ready,p)
        byPlayer[p]=#ready
        print("Encore ready",#ready)
        if #ready==total then task.spawn(start) end
    elseif byPlayer[p] and kind=="result" then
        results[tostring(byPlayer[p])]=data
        for i=1,total do if not results[tostring(i)] then return end end
        task.delay(.8,function() finish("verdict") end)
    elseif kind=="progress" then
        results[tostring(byPlayer[p])]=data
    end
end)
