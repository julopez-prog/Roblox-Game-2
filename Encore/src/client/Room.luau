-- Only the server decides who is seated and when the crowd reacts.
local Players=game:GetService("Players")
local Rig=require(script.Parent.ShowRig)
local I=require(script.Parent.Ink)
local Room={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local palette={"FFBD1D","45C9FF","FC4477","BD92FF","B2ED40","FF7940"}
local skin={"8E4A34","F8BF84","CC824E","613E3D","FFDB9B"}
local cries={"OOOOOOH!","WHOA!","HA HA HA!","OH SNAP!","RUN IT BACK!","BOOOOO!"}
local function part(p,name,size,c)
    return I.make("Part",p,{Name=name,Size=size,Anchored=true,CanTouch=false,CanQuery=false,
        CanCollide=false,CastShadow=false,Color=Color3.fromHex(c),Material=Enum.Material.SmoothPlastic})
end
local function fan(p,i)
    local tint=palette[(i*5)%6+1]
    local h=part(p,"FanFace",V(1.55,1.53,1.27),skin[i%5+1])
    local ui=I.make("SurfaceGui",h,{Face=Enum.NormalId.Back,CanvasSize=Vector2.new(128,128),
        LightInfluence=.1,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize})
    for _,x in ipairs({28,83}) do I.box(ui,x,45,15,23,"261927",6) end
    local mouth=I.box(ui,42,89,43,10,"331633",6)
    local portrait=I.make("ImageLabel",ui,{BackgroundColor3=Color3.fromHex(tint),Size=UDim2.fromScale(1,1),Visible=false,ZIndex=3})
    return {head=h,hair=part(p,"FanCap",V(1.68,.43,1.46),i%3==1 and tint or "271D38"),
        body=part(p,"Crew",V(1.82,1.93,1.13),tint),
        legs=part(p,"Jeans",V(1.56,2.2,.94),"302544"),
        patch=part(p,"Front",V(.53,.52,.15),"FFECBC"),mouth=mouth,image=portrait,
        left=part(p,"Arm",V(.51,1.74,.53),tint),right=part(p,"Arm",V(.51,1.74,.53),tint)}
end
function Room.new(parent,gui)
    local self=setmetatable({parent=parent,roster={},crowd={},walkers={},cache={},nextPage=0},{__index=Room})
    for i=1,12 do self.crowd[i]=fan(parent,i) end
    self.emcee=Rig.new(1,parent,3)
    self.call=I.display(gui.root,"",274,78,412,57,48,"FFE630",-5,3)
    self.call.ZIndex=6
    self.call.Visible=false
    Players.PlayerRemoving:Connect(function(p) self:remove(p) end)
    return self
end
function Room:seat(ids)
    self.roster=ids or {}
    self.nextPage=0
end
function Room:faces(t)
    if t<self.nextPage then return end
    self.nextPage=t+3
    local n=#self.roster
    local offset=n>12 and math.floor(t/3)*12%n or 0
    local order={5,3,1,2,4,6,11,9,7,8,10,12}
    for i,f in ipairs(self.crowd) do
        local rank=order[i]
        local id=rank<=n and self.roster[(rank-1+offset)%n+1] or nil
        f.head:SetAttribute("Spectator",id)
        if id then f.hair.Color=Color3.fromHex("FFCA2E") else f.hair.Color=Color3.fromHex(i%3==1 and palette[(i*5)%6+1] or "271D38") end
        if id and id>0 and self.cache[id]==nil then
            self.cache[id]=false
            task.spawn(function()
                for _=1,3 do
                    local ok,img,ready=pcall(Players.GetUserThumbnailAsync,Players,id,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
                    if ok and ready then
                        self.cache[id]=img
                        if f.head:GetAttribute("Spectator")==id then f.image.Image=img f.image.Visible=true end
                        break
                    end
                    task.wait(2)
                end
            end)
        end
        f.image.Visible=id~=nil and self.cache[id]~=nil and self.cache[id]~=false
        if f.image.Visible then f.image.Image=self.cache[id] end
    end
end
function Room:react(index,t,style)
    self.style=index~=6 and style or nil
    self.cry=index
    self.start=t
    self.call.Text=cries[index]
    self.call.TextColor3=Color3.fromHex(index==6 and "FF6758" or "FFDF21")
end
function Room:step(base,t,show,host,age,rise,mouth)
    self:faces(t)
    local dt=self.start and t-self.start or 10
    local k=self.cry
    self.call.Visible=dt<1.32 and show
    if self.call.Visible then
        self.call.Rotation=-5+math.sin(dt*27)*3
        self.call.TextSize=36+16*sin(dt*2.36)
    end
    for i,f in ipairs(self.crowd) do
        local z=i>6 and -6.6 or -4.7
        local col=(i-1)%6
        local x=(col-2.5)*2.78+(i>6 and 1 or -.45)
        local style=self.style
        local delay=(i%4)*.065
        if style==1 or style==7 or style==11 then delay=col*.048 end
        if style==5 or style==13 then delay=i>6 and 0 or .23 end
        local a=math.clamp((dt-delay)/1.08,0,1)
        local r=sin(pi*a)
        local spring=math.abs(sin(a*pi*(k==3 and 5 or 2)))
        local jump=r*(k==6 and -.32 or k==3 and .45*spring or .6+spring*.74)
        local tilt=r*(k==6 and .34*cos(a*19) or k==3 and sin(a*22)*.46 or .18*sin(i))
        local y=(i>6 and 5.22 or 3.88)+jump+sin(t*5+i)*.1+(rise or 0)*(1.7+sin(i))
        local turn=-x*.032
        local lean=k==2 and -.35*r or 0
        local hand=0
        if style==3 or style==15 then y-=.78*r lean=.34*r
        elseif style==5 or style==11 or style==19 or style==22 or style==23 or style==24 then lean+=r*(.38+.27*sin(a*24))
        elseif style==10 then lean-=.68*r
        elseif style==9 or style==21 or (style==13 and i>6) then y+=.92*r
        elseif style==20 then y-=.44*spring
        elseif style==2 or style==6 or style==12 then hand=r*math.abs(sin(a*math.pi*(style==2 and 1 or 2)))*1.26 end
        if self.block then
            local n,u=self.block.id,self.block.u
            local h=sin(math.pi*u)
            local ripple=sin(math.pi*math.clamp(2*u-col*.16,0,1))
            if n==1 and i==3 then hand=h*1.9 y+=h
            elseif n==2 then hand=ripple*1.9 turn+=ripple*.93
            elseif n==3 then y-=ripple*1.46 lean+=ripple*.76
            elseif n==4 and (i==3 or i==4) then turn+=sin(4*math.pi*u)*.99 y+=.48*h
            elseif n==5 and i>6 then y+=1.23*h hand=h
            elseif n==6 then turn+=h*.9 hand=h*.74
            elseif n==7 and i==4 then y+=2.73*h
            elseif n==8 then y+=ripple hand=1.7*ripple
            elseif n==9 and (i==3 or i==4) then hand=h*1.3
            elseif n==10 then lean+=sin(u*8)*.72 hand+=h end
        end
        local cf=base*C(x,y,z)*A(lean,turn,tilt)
        f.head.CFrame=cf
        f.hair.CFrame=cf*C(0,.78,0)*A(0,0,.13*sin(i))
        f.body.CFrame=cf*C(0,-1.7,0)
        f.legs.CFrame=cf*C(0,-3.59,0)
        f.patch.CFrame=cf*C(0,-1.59,.58)*A(0,0,.77)
        local wave=hand+(k==6 and -.44 or 1.7)*r+sin(t*6+i)*.21+(rise or 0)
        f.left.CFrame=cf*C(-1,-1.27,0)*A(0,0,-.7-wave)*C(0,-.61,0)
        f.right.CFrame=cf*C(1,-1.27,0)*A(0,0,.66+wave)*C(0,-.61,0)
        if r>.01 or f.speaking then
            f.mouth.Size=UDim2.fromOffset(43,10+26*r)
            f.speaking=r>.01
        end
    end
    if host then
        local d=host==1 and 1 or -1
        self.emcee:pose(base*C(d*2.7,0,.1)*A(0,-d*.9,0),t,age>.34,
            {mouth=mouth,gesture=age<2 and 1 or 6,power=.82+.24*sin(t*6),swing=.12*sin(t*7)})
        self.hostOut=true
    elseif self.hostOut~=false then
        self.emcee:pose(base*C(0,-150,0),t,false,{})
        self.hostOut=false
    end
end
function Room:reset()
    self.start=nil self.call.Visible=false self:seat({})
end
function Room:remove(p)
    local w=self.walkers[p]
    if not w then return end
    w.conn:Disconnect()
    for obj,old in pairs(w.hidden) do if obj.Parent then obj.LocalTransparencyModifier=old end end
    w.model:Destroy()
    self.walkers[p]=nil
end
function Room:walk(on,t)

    -- Keep local motion at display frequency. Stationary stage viewers need only
    -- periodic roster checks, plus immediate changes when switching camera mode.
    if not on and self.on==false and t<self.nextRoster then return end
    self.on=on
    self.nextRoster=t+.12
    local user=Players.LocalPlayer
    local here=user.Character and user.Character:FindFirstChild("HumanoidRootPart")
    for _,p in ipairs(Players:GetPlayers()) do
        local ch=p.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        local look=p:GetAttribute("EncoreLook") or 1
        local w=self.walkers[p]
        if w and (w.ch~=ch or look~=w.look) then self:remove(p) w=nil end
        if not root or not hum or not here or (here.Position-root.Position).Magnitude>100 then self:remove(p) continue end
        if not w then
            local model=Instance.new("Model")
            model.Name="StreetMC_"..p.UserId
            model.Parent=workspace
            w={model=model,ch=ch,look=look,hidden={}}
            local function hide(obj)
                if obj:IsA("BasePart") or obj:IsA("Decal") then
                    w.hidden[obj]=obj.LocalTransparencyModifier
                    obj.LocalTransparencyModifier=1
                end
            end
            for _,obj in ipairs(ch:GetDescendants()) do hide(obj) end
            w.conn=ch.DescendantAdded:Connect(hide)
            self.walkers[p]=w
        end
        if p==user then
            for obj in pairs(w.hidden) do if obj.Parent then obj.LocalTransparencyModifier=1 end end
        end
        -- Keep avatars out of the scripted camera even with a full spectator queue.
        if not on or root.Anchored then
            if w.model.Parent then w.model.Parent=nil end
            continue
        end
        if not w.rig then w.rig=Rig.new(1,w.model,w.look) end
        if not w.model.Parent then w.model.Parent=workspace end
        local speed=math.min(1,(root.AssemblyLinearVelocity*V(1,0,1)).Magnitude/13)
        local jump=hum.FloorMaterial==Enum.Material.Air
        local h=hum.HipHeight+root.Size.Y/2
        if hum.RigType==Enum.HumanoidRigType.R6 then h+=2 end
        local dt=math.clamp(t-(w.time or t),0,.1)
        w.time=t
        w.speed=(w.speed or speed)+(speed-(w.speed or speed))*(1-math.exp(-15*dt))
        w.phase=((w.phase or 0)+dt*(7+4*w.speed))%(2*pi)
        local stride=sin(w.phase)*w.speed
        w.rig:pose(root.CFrame*C(0,-h+.12*math.abs(stride),0)*A(0,pi,0),t,false,
            {street=true,step=jump and .52 or .68*stride,arm=jump and 1.24 or .1,lean=.04*stride})
    end
end
return Room
