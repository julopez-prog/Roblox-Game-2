local P=game.Players.LocalPlayer
local R=require(game.ReplicatedStorage.BarBreak.Rules)
local Topics=require(game.ReplicatedStorage.BarBreak.Topics)
local H={}
local sin,cos=math.sin,math.cos
local ink,panel,card,muted,paper,lime,cyan,red="101021","19192E","292940","B7B8D0","FFF9EC","D3FC51","60E7FF","FF7483"
local function make(c,parent,props)
    local obj=Instance.new(c)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function box(parent,x,y,w,h,col)
    return make("Frame",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BorderSizePixel=0,BackgroundColor3=Color3.fromHex(col or ink),BackgroundTransparency=col and 0 or 1})
end
local function text(parent,txt,x,y,w,h,size,col,align)
    return make("TextLabel",parent,{Text=txt,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,TextSize=size,TextColor3=Color3.fromHex(col or paper),Font=Enum.Font.GothamBold,
        TextXAlignment=align or Enum.TextXAlignment.Center,TextWrapped=true})
end
local function button(parent,txt,x,y,w,h,fn,bg,fg,size)
    local b=make("TextButton",parent,{Name=txt,Text=txt,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=Color3.fromHex(bg or card),TextColor3=Color3.fromHex(fg or paper),
        BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=size or 16,TextWrapped=true})
    make("UICorner",b,{CornerRadius=UDim.new(0,7)})
    make("UIPadding",b,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)})
    b.Activated:Connect(fn)
    return b
end
local function grid(parent,rows,cols,y,height,fn,sel)
    local w=math.floor(900/cols)
    local h=math.floor(height/math.ceil(#rows/cols))
    for i,v in ipairs(rows) do
        local title=type(v)=="table" and (v.text or v[1]) or v
        if type(v)=="table" and v.ai then title="AI   /   "..title end
        button(parent,title,34+(i-1)%cols*w,y+math.floor((i-1)/cols)*h,w-8,h-6,
            function() fn(i,v) end,sel==i and lime or card,sel==i and ink or paper,type(v)=="table" and v.text and (#title>75 and 15 or 18) or 17)
    end
end
local function clock() return workspace:GetServerTimeNow() end
function H.new(remote)
    local self=setmetatable({remote=remote,board={},venue=1,data={style=1,kind=1,entry=1,city=1,crew=1,level=3},
        page="home",lines={},free=false,roam=false},{__index=H})
    local screen=make("ScreenGui",P:WaitForChild("PlayerGui"),{Name="BARBREAK",ResetOnSpawn=false,IgnoreGuiInset=true,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=4})
    local root=box(screen,0,0,960,540)
    root.AnchorPoint=Vector2.new(.5,.5)
    root.Position=UDim2.fromScale(.5,.5)
    self.scale=make("UIScale",root,{})
    self.root=root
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
    self.comic=text(root,"",580,117,344,74,42,lime)
    self.comic.Font=Enum.Font.GothamBlack
    self.comic.Rotation=-9
    self.comic.TextStrokeTransparency=0
    self.comic.TextStrokeColor3=Color3.fromHex(ink)
    self.bubble=box(root,0,0,300,60)
    self.bubble.Visible=false
    self.words=text(self.bubble,"",0,0,300,60,16,ink)
    self.words.BackgroundColor3=Color3.fromHex(paper)
    self.words.BackgroundTransparency=0
    make("UICorner",self.words,{CornerRadius=UDim.new(0,12)})
    self.header=box(root,0,0,960,120)
    self.center=box(root,0,0,960,540)
    self.panel=box(root,0,351,960,189,ink)
    self.panel.BackgroundTransparency=.035
    self.apron=box(root,0,540,960,1,ink)
    self.util=box(root,0,0,960,540)
    self.notice=text(root,"",245,105,470,36,16,ink)
    self.notice.BackgroundColor3=Color3.fromHex(lime)
    self.notice.BackgroundTransparency=0
    self.notice.Visible=false
    self.countdown=text(root,"",420,69,120,34,22,lime)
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
    self.bubble.Position=UDim2.fromOffset(math.clamp(px-150,10,650),math.max(self.header.Position.Y.Offset+58,py-60))
    self.bubble.Visible=true
end
function H:impact(label,cut,force,t)
    self.comic.Text=label or ""
    self.comic.TextColor3=Color3.fromHex(cut and paper or lime)
    self.vfx.Visible=force>.05
    if self.vfx.Visible then
        for j,ray in ipairs(self.lines) do ray.BackgroundTransparency=1-.85*force*(.72+.28*math.sin(j+t*23)) end
    end
end
function H:toast(msg)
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
    self.util.Position=UDim2.fromOffset(0,y)
    self.panel.Position=UDim2.fromOffset(0,351+margin*.46)
    self.progress.Position=UDim2.fromOffset(30,347+margin*.46)
    self.apron.Position=UDim2.fromOffset(0,540+margin*.46)
    self.apron.Size=UDim2.fromOffset(960,math.ceil(margin*.54))
    self.apron.Visible=self.panel.Visible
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
            g.Enabled=p and (p.Position-g.Adornee.Position).Magnitude>20 or false
            g:FindFirstChildOfClass("TextButton").TextTransparency=.16+.16*math.sin(t*5)
        end
        if self.live then self.live.TextTransparency=.18+.16*math.sin(t*5) end
        return
    end
    local remain=math.max(0,s.deadline-t)
    if self.pulse then self.pulse.BackgroundColor3=Color3.fromHex(math.abs((t-s.tempo+.3)%.6-.3)<=.12 and lime or panel) end
    self.progress.Size=UDim2.fromOffset(900*math.clamp(remain/math.max(.01,s.deadline-s.started),0,1),4)
    self.countdown.Text=if s.phase=="Pick" or s.phase=="Vote" then math.ceil(remain).."s" else ""
    if self.walk then self.walk.Visible=t-s.started<1.8 self.walk2.Visible=not self.walk.Visible end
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
    self:markersForHub()
    self.live,self.pulse,self.walk,self.ballot=nil,nil,nil,nil
    local a,b,c,u=self.header,self.panel,self.center,self.util
    for _,f in ipairs({a,b,c,u}) do f:ClearAllChildren() end
    local page,d,s=self.page,self.data,self.s
    b.Visible=not self.roam
    self.progress.Visible=false
    self.countdown.Text=""
    local function go(p) return function() self:route(p) end end
    local function heading(str,back)
        text(b,str,34,6,760,32,17,lime,Enum.TextXAlignment.Left)
        if back then button(b,"‹  Back",817,6,108,29,go(back),card,muted,14) end
    end
    local function loadout()
        local v=R.venues[self.venue]
        local stage=self.board[self.venue]
        local open=not stage or stage.phase=="Open"
        heading(v.name:upper().."    /    MAKE IT YOURS","home")
        local rows={{"Style",R.styles[d.style][1],"style"},{"Go-to line",R.types[d.kind][1],"kind"},
            {"Entrance",R.entries[d.entry],"entry"},{"Hometown",R.cities[d.city],"city"},{"Crew",R.crews[d.crew],"crew"}}
        for j,r in ipairs(rows) do
            local x=34+(j-1)*180
            text(b,r[1],x,39,172,21,13,muted)
            button(b,r[2],x,62,172,43,go(r[3]),card,paper,15)
        end
        local solo=self.venue==4
        if open then
            if not solo then
                button(b,"Bot level   "..d.level.." / 5   ›",34,116,222,55,function() d.level=d.level%5+1 self:render() end,card,cyan)
                button(b,"Find a rival",265,116,278,55,function() self:join("duel") end,paper,ink,18)
            end
            button(b,solo and "Start adaptive practice    →" or (self.venue==3 and "Bot exhibition    →" or "Battle a bot    →"),
                solo and 34 or 552,116,solo and 892 or 374,55,function() self:join("bot") end,lime,ink,19)
        elseif stage.phase=="Queue" then
            button(b,"Challenge  "..stage.host,34,116,892,55,function() self:join("duel") end,lime,ink,19)
        else
            self.live=button(b,"LIVE BATTLE — TAP TO WATCH",34,116,892,55,function() self:join("watch") end,lime,ink,19)
        end
    end
    button(u,self.view.low and "FX   LOW" or "FX   FULL",836,19,94,32,function()
        self.view.low=not self.view.low self:render()
    end,ink,muted,13)
    if self.invite and not s then
        button(u,"Dojo invite from "..self.invite,307,75,346,35,function()
            self.venue=4 self.invite=nil self:join("watch")
        end,lime,ink,14)
    end
    if not s then
        if self.roam then
            button(u,"Stage map",390,475,180,46,function() self.roam=false self:route("home") end,lime,ink)
            return
        end
        local badge=box(a,313,14,334,42,ink)
        text(badge,"BAR",6,0,129,42,31,paper,Enum.TextXAlignment.Right).Font=Enum.Font.GothamBlack
        text(badge,"BREAK",137,0,131,42,31,lime,Enum.TextXAlignment.Left).Font=Enum.Font.GothamBlack
        for j=1,4 do
            local h=8+((j*7)%18)
            box(badge,23+j*6,21-h/2,3,h,lime)
            box(badge,281+j*6,21-h/2,3,h,lime)
        end
        if page=="home" then
            heading("CHOOSE A STAGE     /     1v1 RAP BATTLE")
            button(b,"Explore hub",783,5,143,30,function() self.roam=true self:render() end,card,paper,14)
            for i,v in ipairs(R.venues) do
                local info=self.board[i] or {phase="Open",count=0}
                local busy=info.phase~="Open" and info.phase~="Queue"
                local x=34+(i-1)*225
                local btn=button(b,"",x,45,217,124,function()
                    self.venue=i self.view:select(i)
                    if busy and i~=4 then self:join("watch") else self:route("setup") end
                end,card)
                box(btn,-6,0,217,4,v.color)
                text(btn,"0"..i.."    /    "..v.tag,7,10,194,23,12,v.color,Enum.TextXAlignment.Left)
                text(btn,v.name,7,35,195,32,18,paper,Enum.TextXAlignment.Left)
                text(btn,(i==4 and "Adaptive bot" or info.count.." / "..v.cap.." watching"),7,65,192,19,13,muted,Enum.TextXAlignment.Left)
                local label=text(btn,busy and (i==4 and "INVITE ONLY" or "LIVE BATTLE — TAP TO WATCH") or
                    (info.phase=="Queue" and "RIVAL WAITING   →" or "ENTER   →"),7,91,197,21,busy and 11 or 14,v.color,Enum.TextXAlignment.Left)
                if busy then self.live=label end
            end
        elseif page=="setup" then loadout()
        else
            local q=({style={R.styles,"PICK A STYLE"},kind={R.types,"HOW WILL YOU HIT BACK?"},entry={R.entries,"PICK YOUR ENTRANCE"},
                city={R.cities,"WHERE ARE YOU FROM?"},crew={R.crews,"WHO DO YOU REP?"}})[page]
            heading(q[2],"setup")
            grid(b,q[1],#q[1]>8 and 4 or (#q[1]>6 and 4 or 3),43,138,function(j)
                d[page]=j
                if page=="style" then d.kind=R.styles[j][2] end
                self:route("setup")
            end,d[page])
        end
        return
    end
    local f=s.fighters
    local function send(cmd,i,y) self.remote:FireServer(cmd,i,y) end
    button(u,"Leave",742,19,86,32,function() send("Leave") end,ink,muted,14)
    if s.side==0 then button(u,self.free and "Watch" or "Walk",645,19,88,32,function() self.free=not self.free self:render() end,ink,cyan,14) end
    if s.i==4 and s.side==1 then button(u,"Invite",645,19,88,32,go("invite"),ink,cyan,14) end
    local title=({Queue="WAITING FOR RIVAL",Walkout="ON THE MIC",Coin="COIN TOSS",Pick="ROUND  "..math.ceil(s.turn/2).."  /  3",
        Drop="ROUND  "..math.ceil(s.turn/2).."  /  3",Vote="VERDICT",Result="FINAL SCORE"})[s.phase]
    local strip=box(a,325,14,310,45,ink)
    text(strip,title,0,0,310,45,20,lime)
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
            local cardFrame=box(c,j==1 and 621 or 39,137,300,135,ink)
            text(cardFrame,fighter.name,13,8,274,34,24,j==1 and cyan or red)
            text(cardFrame,"RECORD   "..fighter.record.."\nHOMETOWN   "..fighter.city.."\nREPPIN'   "..fighter.crew,10,43,280,85,16)
            if j==1 then self.walk=cardFrame else self.walk2=cardFrame end
        end
        text(b,f[1].name.."    VS    "..f[2].name,10,35,940,55,30)
        text(b,R.styles[f[1].style][1].."     /     "..R.styles[f[2].style][1],0,99,960,32,18,lime)
    elseif s.phase=="Coin" then
        text(b,"Who goes first?",0,56,960,59,29,lime)
    elseif s.phase=="Pick" then
        self.progress.Visible=true
        if s.side==s.active then
            self.pulse=box(a,326,60,308,6,panel)
            if page=="sub" then
                local row=Topics[self.topic]
                heading(row[1]:upper().."    /    PICK A DETAIL","match")
                local subs={}
                for j=3,#row do table.insert(subs,row[j]) end
                grid(b,subs,#subs<=4 and #subs or 3,44,131,function(j) send("Topic",self.topic,j) end)
            elseif page=="lines" then
                heading(self.choices[5] and "TAP TO DROP    /    AI SUGGESTIONS CAN MAKE MISTAKES" or "TAP A LINE WHEN THE LIGHT FLASHES","sub")
                grid(b,self.choices,2,42,143,function(j,row) send("Fire",j,row.text) end)
            else
                heading("YOUR MIC    /    PICK A TOPIC")
                grid(b,Topics,3,43,135,function(i) self.topic=i self:route("sub") end)
            end
        elseif s.side==0 then
            text(b,f[s.active].name.." is picking a line",0,46,960,40,25)
            text(b,"Cheer as soon as the line lands to boost it.",0,97,960,30,17,lime)
        else
            heading(f[s.active].name.." HAS THE MIC"..(s.level and "    /    BOT "..s.level or ""))
            grid(b,{"Taunt","Start a wave","Focus    "..(self.focus or 0).." / 3"},3,43,89,function(j) send("Move",j) end)
            text(b,"Three focus taps soften the camera shake.",0,136,960,26,15,muted)
        end
    elseif s.phase=="Drop" then
        heading(f[s.active].name.."    /    "..(self.bar and self.bar.froze and "FROZE UP!" or self.bar and self.bar.ai and "AI PICK   •   AI CAN MAKE MISTAKES" or "ON THE MIC"))
        self.lyric=text(b,"",32,41,896,74,23)
        if s.side==0 then button(b,"CHEER   +",354,123,252,49,function() send("Cheer") end,lime,ink,18)
        else text(b,s.turn<6 and "UP NEXT    /    "..f[3-s.active].name or "FINAL LINE",0,130,960,29,15,muted) end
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
        button(b,"Back to stages",370,140,220,36,function() send("Leave") end,lime,ink)
    end
end
function H:event(event,data)
    if event=="Board" then
        self.board=data
        if self.roam then self:markersForHub() end
        if not self.s and not self.roam and (self.page=="home" or self.page=="setup") then self:render() end
    elseif event=="State" then
        self.roam=false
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
        if #data==4 or self.page=="lines" then self.choices=data self:route("lines") end
    elseif event=="Bar" then
        self.bar=data
        self.view:bar(data)
        self:render()
    elseif event=="Move" then
        self.focus=data.focus
        self.view:move(data)
        if self.s and self.s.side~=self.s.active and self.page~="invite" then self:render() end
    elseif event=="Cheer" then self:toast("CHEERS    +"..data) self.view.audio:cue("crowd") end
end
return H
