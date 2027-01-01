-- Append to server Main in a temporary Studio test only. No game state is injected.
do
    local test=game:GetService("StudioTestService")
    assert(game:GetService("RunService"):IsStudio() and test:GetTestArgs()=="EncorePair")
    local users=game.Players
    local link=Instance.new("RemoteEvent")
    link.Name="PairCheck"
    local seats,clients,complete={},{},{}
    local venue=1
    local ended=false
    local function finish(reason)
        if ended then return end
        ended=true
        local result=game.HttpService:JSONEncode({reason=reason,connected=#users:GetPlayers(),clients=clients})
        print("ENCORE_PAIR_FINISH",reason,#result)
        test:EndTest(result)
    end
    local function launch()
        if #users:GetPlayers()~=2 then finish("player count") return end
        print("ENCORE_PAIR_START",venue)
        for i,p in ipairs(seats) do
            link:FireClient(p,venue,i,seats[3-i].UserId,venue==1 and require(script.Parent.Culture).line(7554,3).text or nil)
        end
    end
    users.PlayerRemoving:Connect(function() if not ended then finish("disconnect") end end)
    users.PlayerAdded:Connect(function() if #users:GetPlayers()>2 then finish("unexpected client") end end)
    link.OnServerEvent:Connect(function(p,kind,index,report)
        if ended then return end
        local role=table.find(seats,p)
        if kind=="ready" and not role then
            table.insert(seats,p)
            clients[#seats]={id=p.UserId,venues={}}
            print("ENCORE_PAIR_READY",#seats)
            if #seats==2 then task.delay(1,launch) end
        elseif role and index==venue and type(report)=="table" then
            clients[role].venues[venue]=report
            if kind=="done" then
                complete[role]=true
                print("ENCORE_PAIR_DONE",role,venue,#report.bars,report.errors,report.warnings)
                if complete[1] and complete[2] then
                    complete={}
                    if venue==4 then finish("complete") return end
                    venue+=1
                    task.delay(1.1,launch)
                end
            elseif kind=="bar" then
                print("ENCORE_PAIR_BAR",role,index,#report.bars,report.errors,report.warnings)
            end
        end
    end)
    link.Parent=game.ReplicatedStorage
    task.delay(150,function() if #seats<2 then finish("startup timeout") end end)
    task.delay(840,function() finish("timeout") end)
end
