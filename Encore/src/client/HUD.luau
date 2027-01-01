local P=game.Players.LocalPlayer
local R=require(game.ReplicatedStorage.BarBreak.Rules)
local Topics=require(game.ReplicatedStorage.BarBreak.Topics)
local H={}
local sin,cos=math.sin,math.cos
local I=require(script.Parent.Ink)
local menu=require(script.Parent.Marquee)
local make,box,text,button=I.make,I.box,I.label,I.button
local ink,panel,card,muted,paper,lime,cyan,red="0B0912","171324","302C42","DBD6EE","FFF9E9","FFE218","36E4FF","FF687B"
local function grid(parent,rows,cols,y,height,fn,sel)
    local w=math.floor(900/cols)
    local h=math.floor(height/math.ceil(#rows/cols))
    for i,v in ipairs(rows) do
        local title=type(v)=="table" and (v.text or v[1]) or v
        if type(v)=="table" and v.weekly then title="★  "..title end
        button(parent,title,34+(i-1)%cols*w,y+math.floor((i-1)/cols)*h,w-8,h-6,
            function() fn(i,v) end,(sel==i or v.weekly) and lime or card,(sel==i or v.weekly) and ink or paper,type(v)=="table" and v.text and (#title>75 and 15 or 18) or 17)
    end
end
local function clock() return workspace:GetServerTimeNow() end
function H.new(remote)
    local self=setmetatable({remote=remote,board={},venue=1,data={tone=1,praise=4,avatar=1,style=1,kind=1,entry=1,city=1,crew=1,level=3},
        page="home",lines={},free=false,roam=false},{__index=H})
    local screen=make("ScreenGui",P:WaitForChild("PlayerGui"),{Name="BARBREAK",ResetOnSpawn=false,IgnoreGuiInset=true,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=4})
    local root=box(screen,0,0,960,540)
    root.AnchorPoint=Vector2.new(.5,.5)
    root.Position=UDim2.fromScale(.5,.5)
    self.scale=make("UIScale",root,{})
    self.root=root
    if R.useAI then
        local notice=text(root,"AI assists the show and can make mistakes.",12,511,298,21,12,"ECE2F3")
        notice.TextStrokeTransparency=.15
        notice.ZIndex=9
        self.aiNotice=notice
    end
    self.screen=screen
    self.markers={}
    self.vfx=box(root,0,0,960,540)
    for j=1,32 do
        local a=j*math.pi/16
        local ray=box(self.vfx,480+cos(a)*450-65,270+sin(a)*252,130,2,j%3==0 and lime or paper)
        ray.Rotation=math.deg(math.atan2(sin(a)*252,cos(a)*450))
        self.lines[j]=ray
    end
    self.vfx.Visible=false
    self.comic=text(root,"",578,126,344,74,51,lime)
    local plaque=text(root,"",40,79,214,26,15,lime)
    plaque.TextScaled=true
    self.slate=plaque
    plaque.BackgroundTransparency=.12
    plaque.BackgroundColor3=Color3.fromHex(ink)
    plaque.TextStrokeTransparency=.66
    plaque.Visible=false
    plaque.ZIndex=4
    self.comic.Font=Enum.Font.Bangers
    I.make("UIStroke",self.comic,{Thickness=3,Color=Color3.fromHex(ink)})
    self.comic.Rotation=-9
    self.comic.TextStrokeTransparency=0
    self.comic.TextStrokeColor3=Color3.fromHex(ink)
    self.bubble=box(root,0,0,300,60)
    self.bubble.Visible=false
    self.words=text(self.bubble,"",0,0,300,60,16,ink)
    self.words.BackgroundColor3=Color3.fromHex(paper)
    self.words.BackgroundTransparency=0
    make("UICorner",self.words,{CornerRadius=UDim.new(0,12)})
    I.edge(self.words,3)
    self.header=box(root,0,0,960,120)
    self.center=box(root,0,0,960,540)
    self.panel=box(root,0,351,960,189,ink)
    self.panel.BackgroundTransparency=1
    self.blur=make("BlurEffect",game.Lighting,{Name="MenuBlur",Size=11})
    self.apron=box(root,0,540,960,1,ink)
    self.util=box(root,0,0,960,540)
    self.notice=text(root,"",245,102,470,36,16,ink)
    I.edge(self.notice,3)
    self.notice.BackgroundColor3=Color3.fromHex(lime)
    self.notice.BackgroundTransparency=0
    self.notice.Visible=false
    self.countdown=I.display(root,"",420,69,120,34,26,lime,0,2)
    self.progress=box(root,30,347,900,4,lime)
    self.progress.Visible=false
    return self
end
function H:overhead(pos,caption)
    self.bubble.Visible=false
    if not pos or not caption then return end
    local cam=workspace.CurrentCamera
    local point,onScreen=cam:WorldToViewportPoint(pos)
    if not onScreen then return end
    local px=(point.X-cam.ViewportSize.X/2)/self.scale.Scale+480
    local py=(point.Y-cam.ViewportSize.Y/2)/self.scale.Scale+270
    self.words.Text=caption
    self.bubble.Position=UDim2.fromOffset(math.clamp(px-150,10,650),math.max(self.header.Position.Y.Offset+64,py-60))
    self.bubble.Visible=true
end
function H:impact(label,cut,force,t)
    self.comic.Text=label or ""
    self.comic.TextSize=label and math.clamp(420/#label,23,43) or 43
    self.comic.Position=UDim2.fromOffset(self.bar and self.bar.side==2 and 26 or 578,91)
    self.comic.TextColor3=Color3.fromHex(cut and paper or lime)
    self.vfx.Visible=force>.05
    if self.vfx.Visible then
        for j,ray in ipairs(self.lines) do ray.BackgroundTransparency=1-.85*force*(.72+.28*math.sin(j+t*23)) end
    end
end
function H:toast(msg)
    self.notice.Position=UDim2.fromOffset(245,self.s and 269 or 470)
    if self.s and self.s.phase=="Drop" and self.s.side==0 then self.notice.Position=UDim2.fromOffset(245,278) end
    self.notice.Text=msg
    self.notice.Visible=true
    self.untilTime=clock()+2.3
end
function H:markersForHub()
    for _,g in pairs(self.markers) do g:Destroy() end
    self.markers={}
    if not self.roam then return end
    for i,stage in ipairs(self.board) do
        local live=stage.phase~="Open" and stage.phase~="Queue" and stage.phase~="Result"
        local g=make("BillboardGui",P.PlayerGui,{ResetOnSpawn=false,Name="Guide"..i,Adornee=workspace.BarbreakHub["S"..i].Bill,
            Size=UDim2.fromOffset(218,58),AlwaysOnTop=true,Active=true,StudsOffsetWorldSpace=Vector3.new(0,8,0)})
        local title=R.venues[i].name
        local label=live and (i==4 and "INVITE ONLY" or "LIVE BATTLE — TAP TO WATCH") or "OPEN STAGE"
        button(g,title.."\n"..label,0,0,218,58,function()
            self.roam=false
            self.venue=i
            self.view:select(i)
            self:route("setup")
            if live and i~=4 then self:join("watch") end
        end,ink,R.venues[i].color,13)
        self.markers[i]=g
    end
end
function H:tick()
    local size=workspace.CurrentCamera.ViewportSize
    self.scale.Scale=math.min(size.X/960,size.Y/540)
    local margin=math.max(0,(size.Y/self.scale.Scale-540)/2)
    local y=-math.max(0,margin-10)
    self.header.Position=UDim2.fromOffset(0,y)
    if self.aiNotice and (self.s or self.roam) then self.aiNotice.Position=UDim2.fromOffset(6,y+18) end
    self.util.Position=UDim2.fromOffset(0,self.roam and 0 or y)
    local extra=self.page=="lines" and self.s and math.clamp((size.X/size.Y-1.6)*70,0,23) or 0
    self.panel.Position=UDim2.fromOffset(0,351+margin*.46-extra)
    self.progress.Position=UDim2.fromOffset(30,334+margin*.46-extra)
    self.apron.Position=UDim2.fromOffset(0,540+margin*.46)
    self.apron.Size=UDim2.fromOffset(960,math.ceil(margin*.54))
    self.apron.Visible=self.panel.Visible and self.s~=nil
    self.countdown.Position=UDim2.fromOffset(420,y+69)
    local t=clock()
    if self.untilTime and t>self.untilTime then self.notice.Visible=false end
    local s=self.s
    if self.bar and self.lyric and self.lyric.Parent then
        self.lyric.Text=t>=self.bar.at and self.bar.spec.text or "•••"
    end
    if not s then
        for i,g in pairs(self.markers) do
            local p=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
            g.Enabled=p and (p.Position-g.Adornee.Position).Magnitude>20 and not self.preview or false
            g:FindFirstChildOfClass("TextButton").TextTransparency=.16+.16*math.sin(t*5)
        end
        if self.live and self.live.Parent then self.live.TextTransparency=.18+.16*math.sin(t*5) end
        return
    end
    local remain=math.max(0,s.deadline-t)
    if self.react and self.react.Parent and self.bar then
        local f=(t-self.bar.at)/1.5
        self.react.Visible=f>=0 and f<=1
        self.react.Size=UDim2.fromOffset(math.clamp(1-f,0,1)*486,4)
    end
    if self.pulse then self.pulse.BackgroundColor3=Color3.fromHex(math.abs((t-s.tempo+.3)%.6-.3)<=.12 and lime or panel) end
    self.progress.Size=UDim2.fromOffset(900*math.clamp(remain/math.max(.01,s.deadline-s.started),0,1),4)
    self.countdown.Text=if s.phase=="Pick" or s.phase=="Vote" then math.ceil(remain).."s" else ""
    if self.walk then
        self.walk.Visible=t-s.started<R.intro
        self.walk2.Visible=not self.walk.Visible
        local f=s.fighters[self.walk.Visible and 1 or 2]
        self.introText.Text=R.announce(f)
        self.introTitle.Text=R.tones[f.tone or 1]:upper().."    /    "..R.styles[f.style][1]:upper()
    end
    if self.ballot then self.ballot.Transparency=.26+.24*math.sin(t*6) end
end
function H:join(mode)
    self.data.mode=mode
    self.remote:FireServer("Join",self.venue,self.data)
end
function H:route(page)
    self.page=page
    self:render()
end
function H:render()
    if self.lastRoam~=self.roam then
        self.lastRoam=self.roam
        self.remote:FireServer("Roam",self.roam)
        if self.roam then self.remote:FireServer("Board") end
    end
    if not self.roam and self.preview then self.preview=nil self.view:exit() end
    local gui=game:GetService("GuiService")
    if game:GetService("UserInputService").TouchEnabled then
        gui.TouchControlsEnabled=self.roam or (self.s~=nil and self.s.side==0 and self.free)
    end
    self:markersForHub()
    self.live,self.pulse,self.walk,self.ballot=nil,nil,nil,nil
    local a,b,c,u=self.header,self.panel,self.center,self.util
    for _,f in ipairs({a,b,c,u}) do f:ClearAllChildren() end
    local page,d,s=self.page,self.data,self.s
    if self.aiNotice then
        self.aiNotice.Position=UDim2.fromOffset(5,(s or self.roam) and 9 or 511)
    end
    b.Visible=s~=nil and not self.roam
    self.blur.Enabled=not self.roam and not s and not self.view.low
    self.progress.Visible=false
    self.countdown.Text=""
    local function go(p) return function() self:route(p) end end
    local function heading(str,back,compact)
        local h=box(b,32,-8,compact and 640 or back and 733 or 785,42,lime,5,-.6)
        I.edge(h,3) I.gradient(h,"FFF31B","FFA814",11)
        I.dots(h,6,4,8,3,10,"A36609",.75)
        text(h,str,17,0,compact and 601 or back and 701 or 748,42,18,ink,Enum.TextXAlignment.Left)
        if back then button(b,"‹  Back",792,-4,130,39,go(back),"E63722",paper,18) end
    end
    if not s then
        if self.roam then
            button(u,"Stage map",self.preview and 260 or 390,457,180,55,function() self.roam=false self:route("home") end,lime,ink)
            if self.preview then
                local i=self.preview.i
                local strip=box(c,212,5,536,48,ink,12)
                text(strip,(self.preview.demo and "EXHIBITION    /    " or "LIVE    /    ")..R.venues[i].name,4,1,528,45,21,lime)
                button(u,self.preview.demo and "Take the mic" or "Join crowd",466,457,225,55,function()
                    self.venue=i
                    if self.preview.demo then self.roam=false self:route("setup") else self:join("watch") end
                end,cyan,ink,19)
            end
            return
        end
        menu.render(self,c)
        if self.invite then
            button(u,"Watch "..self.invite.." in the dojo",261,487,438,44,function()
                self.venue=4 self.invite=nil self:join("watch")
            end,lime,ink,16)
        end
        return
    end
    local size=workspace.CurrentCamera.ViewportSize
    local extra=page=="lines" and math.clamp((size.X/size.Y-1.6)*70,0,23) or 0
    local slab=box(b,19,2,922,188+extra,ink,10)
    I.edge(slab,3)
    I.gradient(slab,"292336","100E17",82)
    box(slab,0,183+extra,922,4,lime)
    I.dots(slab,3,109,12,6,11,"A896AE",.85)
    button(u,self.view.low and "FX   LOW" or "FX   FULL",836,19,94,34,function()
        self.view.low=not self.view.low self:render()
    end,ink,muted,14)
    local f=s.fighters
    local function send(cmd,i,y) self.remote:FireServer(cmd,i,y) end
    button(u,"Leave",742,19,86,32,function() send("Leave") end,ink,muted,14)
    if s.side==0 then button(u,self.free and "Watch" or "Walk",645,19,88,32,function() self.free=not self.free self:render() end,ink,cyan,14) end
    if s.i==4 and s.side==1 then button(u,"Invite",645,19,88,32,go("invite"),ink,cyan,14) end
    local title=({Queue="WAITING FOR RIVAL",Walkout="HOST   /   DJ GOLD",Coin="COIN TOSS",Pick="ROUND  "..math.ceil(s.turn/2).."  /  "..R.rounds,
        Drop="ROUND  "..math.ceil(s.turn/2).."  /  "..R.rounds,Vote="VERDICT",Result="FINAL SCORE"})[s.phase]
    local strip=box(a,325,14,310,45,ink,7,-1)
    I.edge(strip,3)
    I.display(strip,title,0,0,310,45,29,lime)
    if f[2] and s.turn>0 and s.phase~="Result" and s.phase~="Drop" then
        for j,mc in ipairs(f) do
            local plaque=box(a,j==1 and 186 or 538,69,236,34,j==1 and cyan or red,6,j==1 and -2 or 2)
            I.edge(plaque,2)
            text(plaque,mc.name,3,0,230,34,16,ink)
        end
    end
    if page=="invite" then
        heading("INVITE A FRIEND TO WATCH","match")
        local people={}
        for _,p in ipairs(game.Players:GetPlayers()) do if p~=P then table.insert(people,p) end end
        if #people==0 then text(b,"No other players in this server yet.",0,65,960,50,19) end
        local names={}
        local pages=math.max(1,math.ceil(#people/8))
        local pageNum=math.min(self.invitePage or 1,pages)
        local offset=(pageNum-1)*8
        for j=1,8 do
            local p=people[j+offset]
            if p then names[j]=p.DisplayName end
        end
        if pages>1 then button(b,"More   "..pageNum.."/"..pages,653,6,151,29,function()
            self.invitePage=pageNum%pages+1
            self:render()
        end,card,cyan,14) end
        if #names>0 then grid(b,names,4,44,128,function(j) send("Invite",people[j+offset].UserId) self:route("match") end) end
        return
    end
    if s.phase=="Queue" then
        text(b,"Your stage is open for a challenger.",0,39,960,45,25)
        text(b,"A rival can join from the stage map.",0,94,960,30,16,muted)
    elseif s.phase=="Walkout" then
        for j,fighter in ipairs(f) do
            local cardFrame=box(a,j==1 and 683 or 16,76,300,135,ink,7,j==1 and 3 or -3)
            I.make("UIScale",cardFrame,{Scale=.86})
            I.edge(cardFrame,4,j==1 and cyan or red)
            I.dots(cardFrame,4,74,8,5,11,"82719C",.74)
            text(cardFrame,fighter.name,13,8,274,34,24,j==1 and cyan or red)
            text(cardFrame,"RECORD   "..fighter.record.."\nHOMETOWN   "..fighter.city.."\nREPPIN'   "..fighter.crew,10,43,280,85,16)
            if j==1 then self.walk=cardFrame else self.walk2=cardFrame end
        end
        self.introTitle=I.display(b,"",64,21,832,40,29,lime,-1)
        self.introText=text(b,"",47,63,866,98,25)
    elseif s.phase=="Coin" then
        text(b,s.quick and "Practice toss   /   Your mic first" or "Who goes first?",0,56,960,59,29,lime)
    elseif s.phase=="Pick" then
        self.progress.Visible=true
        if s.side==s.active then
            self.pulse=box(a,326,61,308,7,panel,4)
            if page=="culture" then
                heading("REMIX    /    PICK A REFERENCE","match")
                grid(b,{"Places","People","Animals","Everyday objects","Internet culture","Surprise me"},3,43,135,function(i) send("Culture",i) end)
            elseif page=="sub" then
                local row=Topics[self.topic]
                heading(row[1]:upper().."    /    PICK A DETAIL","match")
                local subs={}
                for j=3,#row do table.insert(subs,row[j]) end
                grid(b,subs,#subs<=4 and #subs or 3,44,131,function(j) send("Topic",self.topic,j) end)
            elseif page=="lines" then
                local remix=self.choices[1].culture~=nil
                heading(remix and "REMIX    /    DROP ON THE BEAT" or "TAP A LINE WHEN THE LIGHT FLASHES",remix and "culture" or "sub")
                grid(b,self.choices,2,42,143+extra,function(j,row) send("Fire",j,row.text) end)
            else
                heading("YOUR MIC    /    PICK A TOPIC",nil,true)
                button(b,"Remix",696,-5,226,40,go("culture"),cyan,ink,19)
                grid(b,Topics,3,43,135,function(i) self.topic=i self:route("sub") end)
            end
        elseif s.side==0 then
            text(b,f[s.active].name.." is picking a line",0,46,960,40,25)
            text(b,"Cheer for a hit. A majority Wack vote brings out the boos.",0,97,960,30,17,lime)
        else
            heading(f[s.active].name.." HAS THE MIC"..(s.level and "    /    BOT "..s.level or ""))
            grid(b,{"Taunt","Start a wave","Focus    "..(self.focus or 0).." / 3"},3,43,89,function(j) send("Move",j) end)
            text(b,"Three focus taps soften the camera shake.",0,136,960,26,15,muted)
        end
    elseif s.phase=="Drop" then
        heading(f[s.active].name.."    /    "..(self.bar and self.bar.froze and "FROZE UP!" or self.bar and self.bar.direction and require(game.ReplicatedStorage.BarBreak.Delivery).moods[self.bar.direction.mood][1]:upper() or "ON THE MIC"))
        self.lyric=text(b,"",32,41,896,74,23)
        if s.side==0 then
            self.react=box(b,232,115,486,4,lime)
            button(b,"CHEER   +",233,123,236,49,function() send("Cheer") end,lime,ink,20)
            button(b,"WACK",483,123,236,49,function() send("Wack") end,red,ink,20)
        else
            local bonus=self.bar and self.bar.bonus and s.side==s.active and "WEEKLY BONUS  +10 XP      •      " or ""
            text(b,bonus..(s.turn<R.rounds*2 and "UP NEXT    /    "..f[3-s.active].name or "FINAL LINE"),0,130,960,29,17,bonus~="" and lime or muted)
        end
    elseif s.phase=="Vote" then
        self.progress.Visible=true
        if s.eligible and not s.voted then
            heading("WHO WON THE ROOM?")
            local glow=box(b,30,41,900,132,lime)
            self.ballot=make("UIStroke",glow,{Color=Color3.fromHex(lime),Thickness=5})
            grid(b,{"Vote  •  "..f[1].name,"Vote  •  "..f[2].name},2,46,125,function(j) send("Vote",j) end)
        else text(b,s.voted and "Vote locked in" or "The crowd is voting",0,64,960,52,26) end
    else
        local result=s.result
        heading((result.judge and "JUDGE" or "CROWD").."    /    "..(result.winner==0 and "DRAW" or f[result.winner].name.." WINS")..
            "     •     VOTES  "..result.votes[1].." – "..result.votes[2])
        for j,row in ipairs(result.scores) do
            local x=35+(j-1)*450
            text(b,f[j].name.."    "..row.total.." / 100",x,42,440,33,20,j==1 and cyan or red)
            local r=row.parts
            text(b,string.format("Wordplay %.1f / 35      Timing %.1f / 25\nImpact %.1f / 25      Clean %.1f / 15",r[1],r[2],r[3],r[4]),x,77,440,54,15)
        end
        button(b,"Stage select",s.side==0 and 370 or 220,137,231,43,function() send("Leave") end,card,paper)
        if s.side>0 then
            button(b,"Rematch",472,137,260,43,function() send("Rematch") end,lime,ink,20)
        end
    end
end
function H:event(event,data)
    if event=="NearExit" and self.preview then
        self.view:exit()
        self.preview=nil
        self:render()
    elseif event=="NearState" and self.roam then
        self.preview=data
        self.view:state(data)
        self:render()
    elseif event=="WarmChant" or (event=="NearWarmChant" and self.preview) then self.view.audio:warmChant(data)
    elseif event=="FrontRow" then self.view.room:seat(data)
    elseif event=="Reaction" or (event=="NearReaction" and self.preview) then self.view:reaction(data)
    elseif event=="NearBar" and self.preview then self.view:bar(data)
    elseif event=="NearMove" and self.preview then self.view:move(data)
    elseif event=="Direction" or (event=="NearDirection" and self.preview) then self.view:direct(data)
    elseif event=="Profile" then
        self.profile=data
        if not self.s and not self.roam then self:render() end
    elseif event=="Rematch" then
        self:toast(data)
    elseif event=="Board" then
        local changed=false
        for j,d in ipairs(data) do
            local old=self.board[j]
            if not old or d.host~=old.host or d.count~=old.count or d.phase~=old.phase then changed=true break end
        end
        self.board=data
        if not changed then return end
        if self.roam then self:markersForHub() end
        if not self.s and not self.roam and (self.page=="home" or self.page=="setup") then self:render() end
    elseif event=="State" then
        self.roam=false
        self.preview=nil
        self.s=data
        self.focus=0
        self.bar=nil
        self.view:state(data)
        self:route("match")
    elseif event=="Exit" then
        self.view:exit()
        self.s,self.bar,self.invite=nil,nil,nil
        self.free=false
        self:route("home")
    elseif event=="Notice" then self:toast(data)
    elseif event=="Invite" then self.invite=data self:render()
    elseif event=="Choices" and self.s and self.s.phase=="Pick" then
        if not data[#data].ai or self.page=="lines" then self.choices=data self:route("lines") end
    elseif event=="Bar" then
        self.bar=data
        self.view:bar(data)
        self:render()
    elseif event=="Move" then
        self.focus=data.focus
        self.view:move(data)
        if self.s and self.s.side~=self.s.active and self.page~="invite" then self:render() end
    elseif event=="Wack" then self:toast("WACK    "..data) self.view.audio:cue("scratch")
    elseif event=="Cheer" then self:toast("CHEERS    +"..data) self.view.audio:cue("crowd") end
end
return H
