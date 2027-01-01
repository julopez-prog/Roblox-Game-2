-- Append to client Main only for the two-client Studio test. Use real Battle inputs.
do
    local Run=game:GetService("RunService")
    assert(Run:IsStudio() and Run:IsClient())
    local link=game.ReplicatedStorage:WaitForChild("PairCheck",60)
    local player=game.Players.LocalPlayer
    local sound=game.SoundService
    local rules=require(shared.Rules)
    local film=require(script.Parent.Cinema)
    local sheet=require(shared.ShotList)
    local probes={}
    local function meter(name)
        local obj=sound:FindFirstChild(name)
        if not obj then return end
        local a=Instance.new("AudioAnalyzer")
        a.SpectrumEnabled=false
        a.Parent=sound
        local wire=Instance.new("Wire")
        wire.SourceInstance=obj
        wire.TargetInstance=a
        wire.Parent=a
        probes[name]=a
    end
    for _,name in {"DeliveryPitch","MusicBus","CrowdBus","Transient","HostBus"} do meter(name) end
    for _,name in rules.stageMusic do meter(name) end
    for k=1,6 do meter("Shout"..k) end
    local function level(name)
        return probes[name] and probes[name].RmsLevel or 0
    end
    local function peak(o,k,value)
        o[k]=math.max(o[k] or 0,math.round(value*1000000))
    end
    local stage,role,guest,report,phase,bar,packet,initial,plan,choice
    local stamp=Instance.new("StringValue",player.PlayerGui)
    stamp.Name="PairProgress"
    local function send(kind)
        stamp.Value=game.HttpService:JSONEncode(report)
        link:FireServer(kind,stage,report)
    end
    game.LogService.MessageOut:Connect(function(m,k)
        if not report or m:find("plugin icon",1,true) then return end
        if k==Enum.MessageType.MessageError then report.errors+=1 end
        if m:find("Failed to load sound",1,true) or m:find("Rate limited",1,true) then
            report.warnings+=1
            if bar then bar.warning=true end
        end
    end)
    Run.RenderStepped:Connect(function()
        if not report then return end
        local view=ui.view
        if phase=="Walkout" then
            for i=1,2 do
                local host=sound["Host"..i]
                if host.IsPlaying then
                    peak(report,"intro"..i,level("HostBus"))
                    if ui.introText and ui.introText.Text==host.Text then report["caption"..i]=true end
                end
            end
        end
        if not bar then return end
        local cam=workspace.CurrentCamera
        if bar.reply then
            if view.room.call.Visible and view.room.cry==bar.reply and view.room.crowd[2].speaking then bar.crowd=true end
            local shout="Shout"..bar.reply
            if sound[shout].IsPlaying then
                if sound.MC1.IsPlaying or sound.MC2.IsPlaying then bar.overlap=true end
                peak(bar,"chant",math.min(level(shout),level("CrowdBus")))
            end
            if not ui.slate.Visible and cam.CFrame.Y<100 and view.fx.n==0 then bar.back=true end
            return
        end
        local show=view.show
        if show.Parent~=workspace or show:GetAttribute("BarId")~=packet.spec.barId or not ui.slate.Visible then return end
        local voice=sound["MC"..packet.side]
        if voice.IsPlaying and voice.Volume>0 then
            if view.audio.adLib then bar.adLib=true end
            local v=level("DeliveryPitch")
            peak(bar,"voice",v)
            local track=sound:FindFirstChild(report.track)
            if v>.00001 and track and track.IsPlaying and track.Volume>.7 then
                peak(bar,"music",math.min(level(report.track),level("MusicBus")))
            end
        end
        peak(bar,"fx",level("Transient"))
        local j=show:GetAttribute("Clause")
        if j and j==#bar.cues+1 then
            local scene=show:GetAttribute("Scene")
            if scene~=plan[j].object.."."..plan[j].action then bar.wrongScene=true end
            table.insert(bar.cues,scene)
            table.insert(bar.ms,math.round((workspace:GetServerTimeNow()-packet.at)*1000))
            bar.guide=show:GetAttribute("GuideId")
            bar.mode=view.drop and view.drop.take and view.drop.take.mode
        end
        if not j or not view.drop or not view.drop.take then return end
        if not initial[j] then initial[j]=view.rigs[packet.side].mic.Position end
        if view.fx.n>0 and view.fx.n<200 and cam.CameraType==Enum.CameraType.Scriptable
            and (cam.CFrame.Y>100)==film.isSet(view.drop.take)
            and (view.rigs[packet.side].mic.Position-initial[j]).Magnitude>.02 then
            local _,left=cam:WorldToViewportPoint(view.rigs[1].mouth.Position)
            local _,right=cam:WorldToViewportPoint(view.rigs[2].mouth.Position)
            if left and right then bar.rendered=bit32.bor(bar.rendered,bit32.lshift(1,j-1)) end
        end
    end)
    local series={{5,2,2},{1,1,5},{1,3,4},{5,2,3},{3,3,6},{2,1,1},{5,1,1},{1,2,3},{3,1,1},{5,3,1},{2,4,5},{4,3,1}}
    -- The private host picks odd turns. Exercise all four regular modes
    -- and a signature even if the adaptive bot picks only one shot type.
    local dojo={[1]={5,2,2},[3]={1,1,5},[5]={1,3,4},[7]={5,2,3},[11]={5,1,1}}
    local draws
    remote.OnClientEvent:Connect(function(event,d)
        if not report then return end
        if event=="State" then
            if d.i~=stage then return end
            phase=d.phase
            report.side=d.side
            if phase~="Drop" and bar then
                bar=nil
                send("bar")
            end
            if phase=="Walkout" and stage==4 and role==1 then remote:FireServer("Invite",guest) end
            if phase=="Pick" and d.active==d.side and d.side>0 then
                local row=stage==4 and dojo[d.turn] or series[d.turn]
                choice=row[3]
                if d.turn==9 then
                    choice=1
                    draws=1
                    remote:FireServer("Culture",6)
                elseif d.turn>9 and stage~=4 then
                    choice=1
                    remote:FireServer("Culture",1+(d.turn+stage)%6)
                else remote:FireServer("Topic",row[1],row[2]) end
            elseif phase=="Vote" and d.side==0 and d.eligible and not d.voted then remote:FireServer("Vote",1)
            elseif phase=="Result" then
                report.winner=d.result.winner
                report.votes=d.result.votes
                remote:FireServer("Leave")
            end
        elseif event=="Invite" and stage==4 and role==2 then
            remote:FireServer("Join",4,{mode="watch"})
        elseif event=="Choices" and choice then
            local k=choice
            if draws then
                local found=false
                for j,option in ipairs(d) do
                    local take=sheet.get({text=option.text,intensityTier=option.tier},option.culture)
                    if take and take.mode==2 then k=j found=true break end
                end
                if not found and draws<20 then
                    draws+=1
                    task.delay(.27,function() remote:FireServer("Culture",6) end)
                    return
                end
                draws=nil
            end
            choice=nil
            task.delay(.36,function() remote:FireServer("Fire",k,d[k].text) end)
        elseif event=="Bar" then
            packet=d
            initial={}
            plan=require(shared.Story).plan(d.spec,d.culture)
            bar={side=d.side,cues={},ms={},expected=#d.spec.beats,rendered=0}
            table.insert(report.bars,bar)
            if stage==4 and role==2 then
                local n=#report.bars
                task.delay(math.max(0,d.at-workspace:GetServerTimeNow()+.45),function()
                    remote:FireServer(n==4 and "Wack" or "Cheer")
                end)
            end
        elseif event=="Reaction" and bar and packet.spec.barId==d.id then
            bar.reply=d.index
            if sound.MC1.IsPlaying or sound.MC2.IsPlaying then bar.lateVoice=true end
        elseif event=="Exit" then
            send("done")
            report=nil
        end
    end)
    link.OnClientEvent:Connect(function(n,i,other,regression)
        stage,role,guest=n,i,other
        report={stage=n,role=i,bars={},errors=0,warnings=0,track=rules.stageMusic[n]}
        if regression then
            -- Recheck the exact Dojo phrase on each machine before matchmaking.
            local spec=require(shared.Timeline).compile(regression,3,"scheme","R07554",2,1)
            local delivery=require(shared.Delivery)
            local voice=sound.MC2
            voice.Text=delivery.reading(spec,delivery.plan(spec).mood)
            local ok,status=pcall(function() return voice:LoadAsync() end)
            report.recheck=ok and status==Enum.AssetFetchStatus.Success and voice.TimeLength>0
        end
        if i==2 then
            if n==4 then return end
            task.wait(.65)
        end
        remote:FireServer("Join",n,{mode=n==4 and "bot" or "duel",level=3,kind=5,style=2,crew=i,city=i,
            entry=(n-1)*2+i,avatar=i,tone=(n+i-2)%4+1,praise=4,quick=n==4})
    end)
    repeat task.wait(.2) until player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Presence==Enum.PlayerPresence.Connected
    task.wait(1)
    link:FireServer("ready")
end
